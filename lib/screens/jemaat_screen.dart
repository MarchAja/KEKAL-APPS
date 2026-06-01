import 'package:flutter/material.dart';
import '../db.dart';
import '../utils.dart';

class JemaatScreen extends StatefulWidget {
  const JemaatScreen({super.key});

  @override
  State<JemaatScreen> createState() => _JemaatScreenState();
}

class _JemaatScreenState extends State<JemaatScreen> {
  List<Map<String, dynamic>> _all = [];
  String _cari = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await DB.instance.getAll('jemaat', orderBy: 'nama ASC');
    if (mounted) setState(() => _all = data);
  }

  List<Map<String, dynamic>> get _items => _cari.isEmpty
      ? _all
      : _all
          .where((j) =>
              (j['nama'] as String).toLowerCase().contains(_cari.toLowerCase()))
          .toList();

  Future<void> _openForm([Map<String, dynamic>? item]) async {
    final nama = TextEditingController(text: item?['nama'] ?? '');
    final alamat = TextEditingController(text: item?['alamat'] ?? '');
    final telepon = TextEditingController(text: item?['telepon'] ?? '');
    DateTime? lahir =
        item?['tanggal_lahir'] != null ? DateTime.parse(item!['tanggal_lahir']) : null;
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
                Text(item == null ? 'Tambah Jemaat' : 'Edit Jemaat',
                    style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 12),
                TextFormField(
                  controller: nama,
                  decoration: const InputDecoration(labelText: 'Nama'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nama wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: alamat,
                  decoration: const InputDecoration(labelText: 'Alamat'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: telepon,
                  decoration: const InputDecoration(labelText: 'Telepon'),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  icon: const Icon(Icons.cake_outlined),
                  label: Text(lahir == null
                      ? 'Pilih Tanggal Lahir (opsional)'
                      : 'Lahir: ${tglFormat(lahir!.toIso8601String())}'),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: lahir ?? DateTime(2000),
                      firstDate: DateTime(1920),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) setSheet(() => lahir = picked);
                  },
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final row = {
                      'nama': nama.text.trim(),
                      'alamat': alamat.text.trim(),
                      'telepon': telepon.text.trim(),
                      'tanggal_lahir':
                          lahir?.toIso8601String().substring(0, 10),
                    };
                    if (item == null) {
                      await DB.instance.insert('jemaat', row);
                    } else {
                      await DB.instance.update('jemaat', item['id'], row);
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

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Scaffold(
      appBar: AppBar(title: const Text('Data Jemaat')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Cari nama jemaat...',
                prefixIcon: Icon(Icons.search),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _cari = v),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('Belum ada data jemaat'))
                : ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final j = items[i];
                      final sub = [j['alamat'], j['telepon']]
                          .where((e) => e != null && e.toString().isNotEmpty)
                          .join(' • ');
                      return Dismissible(
                        key: ValueKey(j['id']),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (_) => konfirmHapus(context),
                        onDismissed: (_) async {
                          await DB.instance.delete('jemaat', j['id']);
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
                                child: Text((j['nama'] as String)
                                    .characters
                                    .first
                                    .toUpperCase())),
                            title: Text(j['nama']),
                            subtitle: sub.isEmpty ? null : Text(sub),
                            onTap: () => _openForm(j),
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
