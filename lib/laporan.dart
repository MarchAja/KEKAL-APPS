import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'db.dart';
import 'utils.dart';

double _sum(List<Map<String, dynamic>> l) =>
    l.fold(0.0, (s, e) => s + (e['jumlah'] as num).toDouble());

Future<List<Map<String, dynamic>>> _bulan(String table, String like) =>
    DB.instance
        .getAll(table, where: 'tanggal LIKE ?', whereArgs: [like], orderBy: 'tanggal ASC');

pw.Widget _seksi(String judul, List<String> headers, List<List<String>> rows) {
  return pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
    pw.SizedBox(height: 14),
    pw.Text(judul,
        style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
    pw.SizedBox(height: 4),
    if (rows.isEmpty)
      pw.Text('Tidak ada data',
          style: const pw.TextStyle(color: PdfColors.grey))
    else
      pw.TableHelper.fromTextArray(
        headers: headers,
        data: rows,
        headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
        headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
        cellAlignment: pw.Alignment.centerLeft,
        cellStyle: const pw.TextStyle(fontSize: 10),
      ),
  ]);
}

/// Membuat laporan keuangan bulan [month] dan menampilkan dialog cetak/bagikan.
Future<void> cetakLaporanBulanan(DateTime month) async {
  final like = '${monthKey(month)}%';
  final persembahan = await _bulan('persembahan', like);
  final perpuluhan = await _bulan('perpuluhan', like);
  final pengeluaran = await _bulan('pengeluaran', like);

  final tp = _sum(persembahan), tt = _sum(perpuluhan), tk = _sum(pengeluaran);
  final masuk = tp + tt;

  final doc = pw.Document();
  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    build: (ctx) => [
      pw.Center(
        child: pw.Column(children: [
          pw.Text('LAPORAN KEUANGAN GEREJA',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.Text('KEKAL APPS'),
          pw.Text(bulanLabel(month),
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        ]),
      ),
      pw.SizedBox(height: 16),
      pw.TableHelper.fromTextArray(
        border: null,
        cellStyle: const pw.TextStyle(fontSize: 12),
        cellAlignments: {1: pw.Alignment.centerRight},
        data: [
          ['Total Persembahan', rupiah(tp)],
          ['Total Perpuluhan', rupiah(tt)],
          ['Total Pemasukan', rupiah(masuk)],
          ['Total Pengeluaran', rupiah(tk)],
          ['Saldo Bulan Ini', rupiah(masuk - tk)],
        ],
      ),
      _seksi('Persembahan', [
        'Tanggal',
        'Kategori',
        'Keterangan',
        'Jumlah'
      ], persembahan
          .map((e) => [
                tglFormat(e['tanggal']),
                (e['kategori'] ?? '-').toString(),
                (e['keterangan'] ?? '-').toString(),
                rupiah(e['jumlah']),
              ])
          .toList()),
      _seksi('Perpuluhan', [
        'Tanggal',
        'Nama Jemaat',
        'Jumlah'
      ], perpuluhan
          .map((e) =>
              [tglFormat(e['tanggal']), e['nama'].toString(), rupiah(e['jumlah'])])
          .toList()),
      _seksi('Pengeluaran', [
        'Tanggal',
        'Keterangan',
        'Jumlah'
      ], pengeluaran
          .map((e) => [
                tglFormat(e['tanggal']),
                (e['keterangan'] ?? '-').toString(),
                rupiah(e['jumlah'])
              ])
          .toList()),
    ],
  ));

  await Printing.layoutPdf(
      onLayout: (format) => doc.save(),
      name: 'Laporan ${bulanLabel(month)}');
}
