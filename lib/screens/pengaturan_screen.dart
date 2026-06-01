import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import '../db.dart';
import '../utils.dart';

class PengaturanScreen extends StatefulWidget {
  const PengaturanScreen({super.key});

  @override
  State<PengaturanScreen> createState() => _PengaturanScreenState();
}

class _PengaturanScreenState extends State<PengaturanScreen> {
  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _backup() async {
    final bytes = await File(await DB.instance.path).readAsBytes();
    final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final result = await FilePicker.saveFile(
      dialogTitle: 'Simpan Backup',
      fileName: 'kekal_backup_$stamp.db',
      bytes: bytes,
    );
    _snack(result == null ? 'Backup dibatalkan' : 'Backup berhasil disimpan');
  }

  Future<void> _restore() async {
    final res = await FilePicker.pickFiles();
    final picked = res?.files.single.path;
    if (picked == null || !mounted) return;
    final ok = await konfirmasi(
        context,
        'Pulihkan data?',
        'Semua data saat ini akan diganti dengan isi file backup.',
        'Pulihkan');
    if (!ok) return;
    await DB.instance.close();
    await File(picked).copy(await DB.instance.path);
    _snack('Data berhasil dipulihkan. Buka kembali aplikasi untuk menyegarkan.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          const _Header('Cadangkan & Pulihkan Data'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.backup_outlined),
                  title: const Text('Backup Data'),
                  subtitle: const Text('Simpan salinan data ke file'),
                  onTap: _backup,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restore_outlined),
                  title: const Text('Restore Data'),
                  subtitle: const Text('Pulihkan data dari file backup'),
                  onTap: _restore,
                ),
              ],
            ),
          ),
          const _Header('Tentang'),
          const Card(
            margin: EdgeInsets.symmetric(horizontal: 12),
            child: ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('KEKAL APPS'),
              subtitle: Text('Aplikasi pengelolaan gereja • offline • versi 1.0'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String text;
  const _Header(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(text,
          style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary)),
    );
  }
}
