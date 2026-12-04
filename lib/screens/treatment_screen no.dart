import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../services/treatment_service.dart';

class TreatmentScreen extends StatefulWidget {
  const TreatmentScreen({super.key});

  @override
  State<TreatmentScreen> createState() => _TreatmentScreenState();
}

class _TreatmentScreenState extends State<TreatmentScreen> {
  final TreatmentService _treatmentService = TreatmentService();
  late Future<List<TreatmentMap>> _treatmentsFuture;

  final formatRp = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    setState(() {
      _treatmentsFuture = _treatmentService.getTreatments();
    });
  }

  void _showFormDialog({TreatmentMap? existingTreatment}) {
    final bool isEdit = existingTreatment != null;

    final namaCtrl = TextEditingController(
      text: isEdit ? existingTreatment['treatment'] : '',
    );
    final waktuCtrl = TextEditingController(
      text: isEdit ? existingTreatment['waktu_menit'].toString() : '',
    );
    final hargaCtrl = TextEditingController(
      text: isEdit ? existingTreatment['harga'].toString() : '',
    );
    final komisiCtrl = TextEditingController(
      text: isEdit ? existingTreatment['komisi'].toString() : '',
    );

    bool isActive = isEdit ? existingTreatment['is_active'] : true;
    bool isHeadcount = isEdit ? (existingTreatment['is_headcount'] ?? false) : false;
    bool isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEdit ? 'Edit Layanan' : 'Tambah Layanan'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: namaCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nama Layanan (Contoh: Haircut)',
                      ),
                    ),
                    TextField(
                      controller: waktuCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Estimasi Waktu (Menit)',
                        suffixText: 'Menit',
                      ),
                    ),
                    TextField(
                      controller: hargaCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Harga Jual (Rp)',
                        prefixText: 'Rp ',
                      ),
                    ),
                    TextField(
                      controller: komisiCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Komisi Barber (Rp)',
                        prefixText: 'Rp ',
                      ),
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      title: const Text('Hitung Sebagai 1 Pengunjung?'),
                      subtitle: Text(
                        isHeadcount
                            ? 'Ya (Misal: Potong Rambut)'
                            : 'Tidak (Hanya Tambahan)',
                      ),
                      value: isHeadcount,
                      activeColor: Colors.blueGrey,
                      onChanged: (val) => setDialogState(() => isHeadcount = val),
                    ),
                    if (isEdit) ...[
                      const Divider(),
                      SwitchListTile(
                        title: const Text('Status Aktif'),
                        subtitle: Text(
                          isActive
                              ? 'Muncul di Kasir'
                              : 'Disembunyikan (Soft Delete)',
                        ),
                        value: isActive,
                        onChanged: (val) => setDialogState(() => isActive = val),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (namaCtrl.text.isEmpty ||
                              waktuCtrl.text.isEmpty ||
                              hargaCtrl.text.isEmpty ||
                              komisiCtrl.text.isEmpty) {
                            return;
                          }

                          setDialogState(() => isSaving = true);
                          try {
                            final nama = namaCtrl.text.trim();
                            final waktu = int.parse(waktuCtrl.text.trim());
                            final harga = int.parse(hargaCtrl.text.trim());
                            final komisi = int.parse(komisiCtrl.text.trim());

                            if (isEdit) {
                              await _treatmentService.updateTreatment(
                                existingTreatment['id'],
                                nama,
                                waktu,
                                harga,
                                komisi,
                                isActive,
                                isHeadcount,
                              );
                            } else {
                              await _treatmentService.addTreatment(
                                nama,
                                waktu,
                                harga,
                                komisi,
                                isHeadcount,
                              );
                            }

                            if (!context.mounted) return;
                            Navigator.pop(context);
                            _refreshData();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isEdit
                                      ? 'Berhasil mengedit layanan!'
                                      : 'Berhasil menambah layanan!',
                                ),
                              ),
                            );
                          } catch (e) {
                            setDialogState(() => isSaving = false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: $e')),
                            );
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildGroupBox(String title, Color borderColor, List<TreatmentMap> items) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$title (${items.length})',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: borderColor,
            ),
          ),
          const SizedBox(height: 8),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('Belum ada data.', style: TextStyle(color: Colors.grey)),
            )
          else
            ...items.map((item) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: item['is_active'] ? Colors.green : Colors.red,
                      child: const Icon(Icons.cut, color: Colors.white, size: 20),
                    ),
                    title: Text(
                      item['treatment'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${formatRp.format(item['harga'])} | Komisi: ${formatRp.format(item['komisi'])} | Waktu: ${item['waktu_menit']} mnt',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blueGrey),
                      onPressed: () => _showFormDialog(existingTreatment: item),
                    ),
                  ),
                )),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Layanan & Harga')),
      body: FutureBuilder<List<TreatmentMap>>(
        future: _treatmentsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Belum ada data layanan.'));
          }

          final treatments = snapshot.data!;
          final utama = treatments.where((t) => t['is_headcount'] == true).toList();
          final tambahan = treatments.where((t) => t['is_headcount'] != true).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            children: [
              _buildGroupBox('Layanan Utama (1 Pengunjung)', Colors.blueGrey, utama),
              const SizedBox(height: 16),
              _buildGroupBox('Layanan Tambahan', Colors.orange, tambahan),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFormDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}