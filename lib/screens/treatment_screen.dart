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
  late Future<List>> _treatmentsFuture;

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

  void _showFormDialog({Map<String, dynamic>? existingTreatment}) {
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
                      onChanged: (val) =>
                          setDialogState(() => isHeadcount = val),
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
                        onChanged: (val) =>
                            setDialogState(() => isActive = val),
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

  // Widget kartu item layanan
  Widget _buildTreatmentCard(Map<String, dynamic> item) {
    final bool isActive = item['is_active'] ?? true;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isActive ? Colors.green : Colors.red,
          child: const Icon(Icons.cut, color: Colors.white, size: 20),
        ),
        title: Text(
          item['treatment'],
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isActive ? Colors.black87 : Colors.grey,
          ),
        ),
        subtitle: Text(
          '${formatRp.format(item['harga'])} | Komisi: ${formatRp.format(item['komisi'])} | Waktu: ${item['waktu_menit']} mnt',
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit, color: Colors.blueGrey),
          onPressed: () => _showFormDialog(existingTreatment: item),
        ),
      ),
    );
  }

  // Widget wadah kelompok dengan border tersendiri
  Widget _buildGroupSection({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required List> items,
    required String emptyText,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.45),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Kelompok
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: accentColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: accentColor,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${items.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 20),

          // Daftar Item dalam Kelompok
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: Text(
                  emptyText,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            )
          else
            ...items.map(_buildTreatmentCard),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Layanan & Harga')),
      body: FutureBuilder<List>>(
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
          final layananUtama = treatments
              .where((t) => t['is_headcount'] == true)
              .toList();
          final layananTambahan = treatments
              .where((t) => t['is_headcount'] != true)
              .toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            children: [
              // 1. KELOMPOK ATAS: Dihitung 1 Pengunjung
              _buildGroupSection(
                title: 'Layanan Utama (1 Pengunjung)',
                subtitle: 'Otomatis dihitung sebagai jumlah pelanggan hadir',
                icon: Icons.person,
                accentColor: Colors.blueGrey,
                items: layananUtama,
                emptyText: 'Belum ada layanan utama.',
              ),
              const SizedBox(height: 16),

              // 2. KELOMPOK BAWAH: Layanan Tambahan
              _buildGroupSection(
                title: 'Layanan Tambahan (Extra)',
                subtitle: 'Tidak menambah hitungan jumlah pengunjung',
                icon: Icons.add_circle_outline,
                accentColor: Colors.orange.shade800,
                items: layananTambahan,
                emptyText: 'Belum ada layanan tambahan.',
              ),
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