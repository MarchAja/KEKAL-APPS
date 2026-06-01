import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

final _rp =
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

String rupiah(num v) => _rp.format(v);
String tglFormat(String iso) =>
    DateFormat('dd MMM yyyy', 'id_ID').format(DateTime.parse(iso));
String bulanLabel(DateTime d) => DateFormat('MMMM yyyy', 'id_ID').format(d);
String bulanSingkat(DateTime d) => DateFormat('MMMM', 'id_ID').format(d);
String monthKey(DateTime d) => DateFormat('yyyy-MM').format(d);

/// Dialog konfirmasi umum. Mengembalikan true bila pengguna setuju.
Future<bool> konfirmasi(BuildContext context, String title,
    [String? pesan, String teksAksi = 'Ya']) async {
  final hasil = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: pesan == null ? null : Text(pesan),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal')),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true), child: Text(teksAksi)),
      ],
    ),
  );
  return hasil ?? false;
}

Future<bool> konfirmHapus(BuildContext context) =>
    konfirmasi(context, 'Hapus data?',
        'Data yang dihapus tidak dapat dikembalikan.', 'Hapus');

/// Kartu ringkasan angka untuk dashboard.
class SummaryCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const SummaryCard(
      {super.key,
      required this.icon,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
                radius: 18,
                backgroundColor: color.withValues(alpha: 0.15),
                child: Icon(icon, color: color, size: 20)),
            const SizedBox(height: 10),
            Text(value,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }
}

/// Bar penampil total nominal di atas daftar.
class TotalBar extends StatelessWidget {
  final String label;
  final double value;
  final Color? color;
  const TotalBar(
      {super.key, required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = color ?? cs.primaryContainer;
    final fg = color != null ? Colors.white : cs.onPrimaryContainer;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: fg)),
          const SizedBox(height: 4),
          Text(rupiah(value),
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(color: fg, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
