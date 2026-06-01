import 'package:flutter/material.dart';
import '../db.dart';
import '../laporan.dart';
import '../utils.dart';
import 'rekap_perpuluhan_screen.dart';

const kategoriPersembahan = [
  'Mingguan',
  'Pembangunan',
  'Syukur',
  'Diakonia',
  'Lainnya'
];

class KeuanganScreen extends StatefulWidget {
  const KeuanganScreen({super.key});

  @override
  State<KeuanganScreen> createState() => _KeuanganScreenState();
}

class _KeuanganScreenState extends State<KeuanganScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 3, vsync: this)
    ..addListener(() => setState(() {}));
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  void _shift(int d) =>
      setState(() => _month = DateTime(_month.year, _month.month + d));

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keuangan'),
        actions: [
          if (_tab.index == 1)
            IconButton(
              tooltip: 'Rekap per Jemaat',
              icon: const Icon(Icons.leaderboard_outlined),
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const RekapPerpuluhanScreen())),
            ),
          IconButton(
            tooltip: 'Cetak Laporan Bulan Ini',
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () => cetakLaporanBulanan(_month),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Column(
            children: [
              Container(
                color: cs.primary,
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                        color: cs.onPrimary,
                        onPressed: () => _shift(-1),
                        icon: const Icon(Icons.chevron_left)),
                    Text(bulanLabel(_month),
                        style: TextStyle(
                            color: cs.onPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 16)),
                    IconButton(
                        color: cs.onPrimary,
                        onPressed: () => _shift(1),
                        icon: const Icon(Icons.chevron_right)),
                  ],
                ),
              ),
              TabBar(
                controller: _tab,
                labelColor: cs.onPrimary,
                unselectedLabelColor: cs.onPrimary.withValues(alpha: 0.7),
                indicatorColor: cs.onPrimary,
                tabs: const [
                  Tab(text: 'Persembahan'),
                  Tab(text: 'Perpuluhan'),
                  Tab(text: 'Pengeluaran'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          TransaksiView(
              table: 'persembahan',
              fieldKey: 'keterangan',
              fieldLabel: 'Keterangan (opsional)',
              fieldRequired: false,
              warna: Colors.green,
              useKategori: true,
              month: _month),
          TransaksiView(
              table: 'perpuluhan',
              fieldKey: 'nama',
              fieldLabel: 'Nama Jemaat',
              fieldRequired: true,
              warna: Colors.teal,
              month: _month),
          TransaksiView(
              table: 'pengeluaran',
              fieldKey: 'keterangan',
              fieldLabel: 'Keterangan',
              fieldRequired: true,
              warna: Colors.redAccent,
              month: _month),
        ],
      ),
    );
  }
}

class TransaksiView extends StatefulWidget {
  final String table, fieldKey, fieldLabel;
  final bool fieldRequired;
  final bool useKategori;
  final Color warna;
  final DateTime month;
  const TransaksiView(
      {super.key,
      required this.table,
      required this.fieldKey,
      required this.fieldLabel,
      required this.fieldRequired,
      required this.warna,
      required this.month,
      this.useKategori = false});

  @override
  State<TransaksiView> createState() => _TransaksiViewState();
}

class _TransaksiViewState extends State<TransaksiView> {
  List<Map<String, dynamic>> _items = [];
  double _total = 0;
  String? _filterKategori;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(TransaksiView old) {
    super.didUpdateWidget(old);
    if (old.month != widget.month) _load();
  }

  Future<void> _load() async {
    var where = 'tanggal LIKE ?';
    final args = <Object?>['${monthKey(widget.month)}%'];
    if (widget.useKategori && _filterKategori != null) {
      where += ' AND kategori = ?';
      args.add(_filterKategori);
    }
    final data = await DB.instance.getAll(widget.table,
        where: where, whereArgs: args, orderBy: 'tanggal DESC, id DESC');
    final t =
        await DB.instance.total(widget.table, where: where, whereArgs: args);
    if (!mounted) return;
    setState(() {
      _items = data;
      _total = t;
    });
  }

  Future<void> _openForm([Map<String, dynamic>? item]) async {
    var tanggal =
        item != null ? DateTime.parse(item['tanggal']) : DateTime.now();
    var kategori = item?['kategori'] ?? kategoriPersembahan.first;
    final jumlah = TextEditingController(
        text: item != null ? (item['jumlah'] as num).toStringAsFixed(0) : '');
    final field = TextEditingController(text: item?[widget.fieldKey] ?? '');
    final formKey = GlobalKey<FormState>();

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
              left: 16,
              right: 16,
              top: 16),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(item == null ? 'Tambah Data' : 'Edit Data',
                    style: Theme.of(ctx).textTheme.titleLarge),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Tanggal'),
                  subtitle: Text(tglFormat(tanggal.toIso8601String())),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: tanggal,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setSheet(() => tanggal = picked);
                  },
                ),
                if (widget.useKategori)
                  DropdownButtonFormField<String>(
                    initialValue: kategori,
                    decoration: const InputDecoration(labelText: 'Kategori'),
                    items: kategoriPersembahan
                        .map((k) =>
                            DropdownMenuItem(value: k, child: Text(k)))
                        .toList(),
                    onChanged: (v) => kategori = v,
                  ),
                if (widget.useKategori) const SizedBox(height: 12),
                TextFormField(
                  controller: field,
                  decoration: InputDecoration(labelText: widget.fieldLabel),
                  validator: widget.fieldRequired
                      ? (v) => (v == null || v.trim().isEmpty)
                          ? 'Wajib diisi'
                          : null
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: jumlah,
                  decoration: const InputDecoration(labelText: 'Jumlah (Rp)'),
                  keyboardType: TextInputType.number,
                  validator: (v) => (double.tryParse(v ?? '') == null)
                      ? 'Masukkan angka yang valid'
                      : null,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final row = {
                      'tanggal': tanggal.toIso8601String().substring(0, 10),
                      'jumlah': double.parse(jumlah.text),
                      widget.fieldKey: field.text.trim(),
                      if (widget.useKategori) 'kategori': kategori,
                    };
                    if (item == null) {
                      await DB.instance.insert(widget.table, row);
                    } else {
                      await DB.instance.update(widget.table, item['id'], row);
                    }
                    if (ctx.mounted) Navigator.pop(ctx, true);
                  },
                  child: const Text('Simpan'),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
    if (saved == true) _load();
  }

  Widget _filterBar() {
    final pilihan = <String?>[null, ...kategoriPersembahan];
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: pilihan.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final k = pilihan[i];
          return ChoiceChip(
            label: Text(k ?? 'Semua'),
            selected: _filterKategori == k,
            onSelected: (_) {
              setState(() => _filterKategori = k);
              _load();
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          TotalBar(
              label: 'Total ${bulanLabel(widget.month)}',
              value: _total,
              color: widget.warna),
          if (widget.useKategori) _filterBar(),
          Expanded(
            child: _items.isEmpty
                ? const Center(child: Text('Belum ada data pada bulan ini'))
                : ListView.builder(
                    itemCount: _items.length,
                    itemBuilder: (_, i) {
                      final p = _items[i];
                      final judul = (p[widget.fieldKey] ?? '').toString();
                      final sub = [
                        if (widget.useKategori) p['kategori'],
                        tglFormat(p['tanggal'])
                      ].where((e) => e != null).join(' • ');
                      return Dismissible(
                        key: ValueKey(p['id']),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (_) => konfirmHapus(context),
                        onDismissed: (_) async {
                          await DB.instance.delete(widget.table, p['id']);
                          _load();
                        },
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        child: Card(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor:
                                  widget.warna.withValues(alpha: 0.15),
                              child: Icon(Icons.receipt_long,
                                  color: widget.warna, size: 20),
                            ),
                            title: Text(
                                judul.isEmpty ? '(tanpa keterangan)' : judul),
                            subtitle: Text(sub),
                            trailing: Text(rupiah(p['jumlah']),
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: widget.warna)),
                            onTap: () => _openForm(p),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
