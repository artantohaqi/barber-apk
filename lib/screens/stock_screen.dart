import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../services/stock_service.dart';

class StockScreen extends StatefulWidget {
  const StockScreen({super.key});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  final StockService _stockService = StockService();
  final formatRp = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  List<StockMap> _stocks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchStocks();
  }

  Future<void> _fetchStocks() async {
    setState(() => _isLoading = true);
    try {
      final data = await _stockService.getStocks();
      if (!mounted) return;
      setState(() => _stocks = data);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showFormDialog({StockMap? existingStock}) {
    final bool isEdit = existingStock != null;

    final namaCtrl = TextEditingController(
      text: isEdit ? existingStock['stok'] : '',
    );
    final jumlahCtrl = TextEditingController(
      text: isEdit ? existingStock['jumlah'].toString() : '',
    );
    final satuanCtrl = TextEditingController(
      text: isEdit ? existingStock['satuan'] : '',
    );
    final hppCtrl = TextEditingController(
      text: isEdit ? existingStock['hpp'].toString() : '0',
    );
    final ketCtrl = TextEditingController(
      text: isEdit ? (existingStock['keterangan'] ?? '') : '',
    );
    bool isActive = isEdit ? (existingStock['is_active'] ?? true) : true;
    bool isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: Text(
                isEdit ? 'Edit Stok' : 'Tambah Stok',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: namaCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nama Barang (Contoh: Pomade)',
                      ),
                    ),
                    TextField(
                      controller: jumlahCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Jumlah Stok',
                      ),
                    ),
                    TextField(
                      controller: satuanCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Satuan (Contoh: pcs, botol, box)',
                      ),
                    ),
                    TextField(
                      controller: hppCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'HPP / Harga Beli (Rp)',
                        prefixText: 'Rp ',
                      ),
                    ),
                    TextField(
                      controller: ketCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Keterangan (Opsional)',
                      ),
                    ),
                    if (isEdit) ...[
                      const SizedBox(height: 12),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Status Aktif'),
                        value: isActive,
                        onChanged: (val) => setDialogState(() => isActive = val),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.pop(dialogCtx),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (namaCtrl.text.trim().isEmpty ||
                              jumlahCtrl.text.trim().isEmpty ||
                              satuanCtrl.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Nama barang, jumlah, dan satuan wajib diisi!',
                                ),
                              ),
                            );
                            return;
                          }

                          setDialogState(() => isSaving = true);
                          try {
                            final stok = namaCtrl.text.trim();
                            final jumlah = int.parse(jumlahCtrl.text.trim());
                            final satuan = satuanCtrl.text.trim();
                            final hpp = int.tryParse(hppCtrl.text.trim()) ?? 0;
                            final keterangan = ketCtrl.text.trim();

                            if (isEdit) {
                              await _stockService.updateStock(
                                id: existingStock['id'],
                                stok: stok,
                                jumlah: jumlah,
                                satuan: satuan,
                                hpp: hpp,
                                keterangan: keterangan,
                                isActive: isActive,
                              );
                            } else {
                              await _stockService.addStock(
                                stok: stok,
                                jumlah: jumlah,
                                satuan: satuan,
                                hpp: hpp,
                                keterangan: keterangan,
                              );
                            }

                            if (!dialogCtx.mounted) return;
                            Navigator.pop(dialogCtx);
                            _fetchStocks();
                          } catch (e) {
                            setDialogState(() => isSaving = false);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error: $e')),
                              );
                            }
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

  Future<void> _deleteStock(int id, String namaBarang) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Stok?'),
        content: Text('Data "$namaBarang" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _stockService.deleteStock(id);
        _fetchStocks();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stok Barang')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _stocks.isEmpty
              ? const Center(child: Text('Belum ada data stok.'))
              : ListView.builder(
                  itemCount: _stocks.length,
                  itemBuilder: (context, index) {
                    final item = _stocks[index];
                    final bool isActive = item['is_active'] ?? true;
                    final String ket = (item['keterangan'] ?? '').toString();

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              isActive ? Colors.blueGrey : Colors.grey,
                          child: const Icon(
                            Icons.inventory_2,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          item['stok'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          ket.isEmpty
                              ? 'Sisa: ${item['jumlah']} ${item['satuan']} | HPP: ${formatRp.format(item['hpp'] ?? 0)}'
                              : 'Sisa: ${item['jumlah']} ${item['satuan']} | HPP: ${formatRp.format(item['hpp'] ?? 0)}\n$ket',
                        ),
                        isThreeLine: ket.isNotEmpty,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.edit,
                                size: 20,
                                color: Colors.orange,
                              ),
                              onPressed: () =>
                                  _showFormDialog(existingStock: item),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                size: 20,
                                color: Colors.red,
                              ),
                              onPressed: () =>
                                  _deleteStock(item['id'], item['stok']),
                            ),
                          ],
                        ),
                      ),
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