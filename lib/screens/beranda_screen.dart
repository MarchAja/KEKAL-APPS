import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db.dart';
import '../utils.dart';

class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  int _jemaat = 0;
  double _persembahan = 0, _perpuluhan = 0, _pengeluaran = 0, _saldo = 0;
  List<Map<String, dynamic>> _ultah = [];
  List<double> _chartVals = [];
  List<String> _chartLabels = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final now = DateTime.now();
    final bln = '${monthKey(now)}%';
    final mm = monthKey(now).substring(5); // 'MM'

    final jemaat = await DB.instance.count('jemaat');
    final persembahanBln = await DB.instance
        .total('persembahan', where: 'tanggal LIKE ?', whereArgs: [bln]);
    final perpuluhanBln = await DB.instance
        .total('perpuluhan', where: 'tanggal LIKE ?', whereArgs: [bln]);
    final pengeluaranBln = await DB.instance
        .total('pengeluaran', where: 'tanggal LIKE ?', whereArgs: [bln]);
    final masuk = await DB.instance.total('persembahan') +
        await DB.instance.total('perpuluhan');
    final keluar = await DB.instance.total('pengeluaran');
    final ultah = await DB.instance.getAll('jemaat',
        where: "tanggal_lahir IS NOT NULL AND substr(tanggal_lahir,6,2)=?",
        whereArgs: [mm],
        orderBy: 'substr(tanggal_lahir,9,2) ASC');

    final vals = <double>[];
    final labels = <String>[];
    for (var i = 5; i >= 0; i--) {
      final m = DateTime(now.year, now.month - i);
      final k = '${monthKey(m)}%';
      final p = await DB.instance
          .total('persembahan', where: 'tanggal LIKE ?', whereArgs: [k]);
      final t = await DB.instance
          .total('perpuluhan', where: 'tanggal LIKE ?', whereArgs: [k]);
      vals.add(p + t);
      labels.add(DateFormat('MMM', 'id_ID').format(m));
    }

    if (!mounted) return;
    setState(() {
      _jemaat = jemaat;
      _persembahan = persembahanBln;
      _perpuluhan = perpuluhanBln;
      _pengeluaran = pengeluaranBln;
      _saldo = masuk - keluar;
      _ultah = ultah;
      _chartVals = vals;
      _chartLabels = labels;
      _loading = false;
    });
  }

  Widget _chartCard() {
    final cs = Theme.of(context).colorScheme;
    final maxV =
        _chartVals.isEmpty ? 0.0 : _chartVals.reduce((a, b) => a > b ? a : b);
    final maxY = maxV <= 0 ? 1.0 : maxV * 1.2;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
        child: SizedBox(
          height: 180,
          child: BarChart(BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: maxY,
            barTouchData: BarTouchData(enabled: false),
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    final i = value.toInt();
                    if (i < 0 || i >= _chartLabels.length) {
                      return const SizedBox();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(_chartLabels[i],
                          style: const TextStyle(fontSize: 11)),
                    );
                  },
                ),
              ),
            ),
            barGroups: [
              for (var i = 0; i < _chartVals.length; i++)
                BarChartGroupData(x: i, barRods: [
                  BarChartRodData(
                    toY: _chartVals[i],
                    color: cs.primary,
                    width: 18,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(4)),
                  ),
                ]),
            ],
          )),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('KEKAL APPS')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                        color: cs.primary,
                        borderRadius: BorderRadius.circular(20)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Saldo Kas',
                            style: TextStyle(color: cs.onPrimary)),
                        const SizedBox(height: 6),
                        Text(rupiah(_saldo),
                            style: TextStyle(
                                color: cs.onPrimary,
                                fontSize: 30,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Ringkasan ${bulanLabel(DateTime.now())}',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.5,
                    children: [
                      SummaryCard(
                          icon: Icons.people,
                          label: 'Jumlah Jemaat',
                          value: '$_jemaat orang',
                          color: Colors.indigo),
                      SummaryCard(
                          icon: Icons.volunteer_activism,
                          label: 'Persembahan',
                          value: rupiah(_persembahan),
                          color: Colors.green),
                      SummaryCard(
                          icon: Icons.savings,
                          label: 'Perpuluhan',
                          value: rupiah(_perpuluhan),
                          color: Colors.teal),
                      SummaryCard(
                          icon: Icons.shopping_cart,
                          label: 'Pengeluaran',
                          value: rupiah(_pengeluaran),
                          color: Colors.redAccent),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Pemasukan 6 Bulan Terakhir',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  _chartCard(),
                  const SizedBox(height: 16),
                  Text('Ulang Tahun Bulan Ini',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  if (_ultah.isEmpty)
                    const Card(
                      child: ListTile(
                        leading: Icon(Icons.cake_outlined),
                        title: Text('Tidak ada yang berulang tahun bulan ini'),
                      ),
                    )
                  else
                    Card(
                      child: Column(
                        children: _ultah.map((j) {
                          final tgl = DateTime.parse(j['tanggal_lahir']);
                          return ListTile(
                            leading: const CircleAvatar(
                                child: Icon(Icons.cake, size: 20)),
                            title: Text(j['nama']),
                            trailing: Text('${tgl.day} ${bulanSingkat(tgl)}'),
                          );
                        }).toList(),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
