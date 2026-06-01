import 'package:flutter/material.dart';
import '../db.dart';
import '../utils.dart';

class RekapPerpuluhanScreen extends StatefulWidget {
  const RekapPerpuluhanScreen({super.key});

  @override
  State<RekapPerpuluhanScreen> createState() => _RekapPerpuluhanScreenState();
}

class _RekapPerpuluhanScreenState extends State<RekapPerpuluhanScreen> {
  List<Map<String, dynamic>> _rekap = [];
  double _total = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await DB.instance.rekapPerNama('perpuluhan');
    if (!mounted) return;
    setState(() {
      _rekap = data;
      _total = data.fold(0.0, (s, e) => s + (e['total'] as num).toDouble());
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rekap Perpuluhan per Jemaat')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                TotalBar(label: 'Total Semua Perpuluhan', value: _total),
                Expanded(
                  child: _rekap.isEmpty
                      ? const Center(child: Text('Belum ada data perpuluhan'))
                      : ListView.builder(
                          itemCount: _rekap.length,
                          itemBuilder: (_, i) {
                            final r = _rekap[i];
                            return Card(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 4),
                              child: ListTile(
                                leading: CircleAvatar(child: Text('${i + 1}')),
                                title: Text(r['nama']),
                                subtitle: Text('${r['jml']} kali memberi'),
                                trailing: Text(rupiah(r['total']),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
