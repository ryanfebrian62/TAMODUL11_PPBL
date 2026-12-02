import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/tanaman.dart';
import '../services/tanaman_service.dart';
import 'package:intl/intl.dart';

class TanamanScreen extends StatefulWidget {
  const TanamanScreen({super.key});

  @override
  State<TanamanScreen> createState() => _TanamanScreenState();
}

class _TanamanScreenState extends State<TanamanScreen> {
  final TanamanService service = TanamanService();
  late Future<List<Tanaman>> futureTanaman;

  final Color primaryGreen = const Color(0xFF168A55);

  @override
  void initState() {
    super.initState();
    futureTanaman = service.getTanaman();
  }

  void refreshData() {
    setState(() {
      futureTanaman = service.getTanaman();
    });
  }

  void tampilPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> bukaForm({Tanaman? tanaman}) async {
    final namaController = TextEditingController(
      text: tanaman?.namaTanaman ?? '',
    );
    final jenisController = TextEditingController(
      text: tanaman?.jenisTanaman ?? '',
    );
    final jumlahController = TextEditingController(
      text: tanaman?.jumlah.toString() ?? '',
    );
    final lokasiController = TextEditingController(text: tanaman?.lokasi ?? '');

    DateTime tanggal = tanaman?.tanggalPenanaman ?? DateTime.now();
    String kondisi = tanaman?.kondisi ?? 'Sehat';
    bool loading = false;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(tanaman == null ? 'Tambah Tanaman' : 'Edit Tanaman'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: namaController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Tanaman',
                        prefixIcon: Icon(Icons.eco),
                      ),
                    ),
                    const SizedBox(height: 10),

                    TextField(
                      controller: jenisController,
                      decoration: const InputDecoration(
                        labelText: 'Jenis Tanaman',
                        prefixIcon: Icon(Icons.category),
                      ),
                    ),
                    const SizedBox(height: 10),

                    TextField(
                      controller: jumlahController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Jumlah Tanaman',
                        prefixIcon: Icon(Icons.numbers),
                      ),
                    ),
                    const SizedBox(height: 10),

                    TextField(
                      controller: lokasiController,
                      decoration: const InputDecoration(
                        labelText: 'Lokasi Penanaman',
                        prefixIcon: Icon(Icons.location_on),
                      ),
                    ),
                    const SizedBox(height: 15),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Tanggal Penanaman',
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                    ),

                    TextButton.icon(
                      onPressed: () async {
                        final selected = await showDatePicker(
                          context: context,
                          initialDate: tanggal,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                        );

                        if (selected != null) {
                          setDialogState(() {
                            tanggal = selected;
                          });
                        }
                      },
                      icon: const Icon(Icons.calendar_month),
                      label: Text(DateFormat('dd-MM-yyyy').format(tanggal)),
                    ),

                    const SizedBox(height: 10),

                    DropdownButtonFormField<String>(
                      value: kondisi,
                      decoration: const InputDecoration(
                        labelText: 'Kondisi Tanaman',
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Sehat', child: Text('Sehat')),
                        DropdownMenuItem(
                          value: 'Perlu Perawatan',
                          child: Text('Perlu Perawatan'),
                        ),
                        DropdownMenuItem(value: 'Rusak', child: Text('Rusak')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            kondisi = value;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),

              actions: [
                TextButton(
                  onPressed: loading
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),

                ElevatedButton(
                  onPressed: loading
                      ? null
                      : () async {
                          if (namaController.text.trim().isEmpty ||
                              jenisController.text.trim().isEmpty ||
                              jumlahController.text.trim().isEmpty ||
                              lokasiController.text.trim().isEmpty) {
                            tampilPesan('Semua kolom wajib diisi');
                            return;
                          }

                          final jumlah = int.tryParse(
                            jumlahController.text.trim(),
                          );

                          if (jumlah == null || jumlah <= 0) {
                            tampilPesan(
                              'Jumlah harus berupa angka lebih dari 0',
                            );
                            return;
                          }

                          setDialogState(() {
                            loading = true;
                          });

                          try {
                            final user =
                                Supabase.instance.client.auth.currentUser;

                            if (user == null) {
                              throw Exception('Silakan login kembali');
                            }

                            final data = Tanaman(
                              id: tanaman?.id ?? '',
                              userId: user.id,
                              namaTanaman: namaController.text.trim(),
                              jenisTanaman: jenisController.text.trim(),
                              jumlah: jumlah,
                              lokasi: lokasiController.text.trim(),
                              tanggalPenanaman: tanggal,
                              kondisi: kondisi,
                            );

                            if (tanaman == null) {
                              await service.tambahTanaman(data);
                            } else {
                              await service.ubahTanaman(data);
                            }

                            if (!mounted) return;

                            Navigator.pop(dialogContext);
                            refreshData();

                            tampilPesan(
                              tanaman == null
                                  ? 'Data tanaman berhasil ditambahkan'
                                  : 'Data tanaman berhasil diperbarui',
                            );
                          } catch (e) {
                            setDialogState(() {
                              loading = false;
                            });

                            tampilPesan('Gagal menyimpan data: $e');
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    foregroundColor: Colors.white,
                  ),
                  child: loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    namaController.dispose();
    jenisController.dispose();
    jumlahController.dispose();
    lokasiController.dispose();
  }

  Future<void> konfirmasiHapus(Tanaman tanaman) async {
    final hasil = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Tanaman'),
        content: Text(
          'Apakah kamu yakin ingin menghapus '
          '${tanaman.namaTanaman}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (hasil == true) {
      try {
        await service.hapusTanaman(tanaman.id);
        refreshData();
        tampilPesan('Data tanaman berhasil dihapus');
      } catch (e) {
        tampilPesan('Gagal menghapus data: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9F5),
      appBar: AppBar(
        title: const Text(
          'Data Tanaman',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Tanaman>>(
        future: futureTanaman,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 50,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Gagal memuat data tanaman',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                    ),
                    TextButton(
                      onPressed: refreshData,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final tanamanList = snapshot.data ?? [];

          if (tanamanList.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.nature, size: 75, color: Colors.grey),
                  SizedBox(height: 15),
                  Text(
                    'Belum Ada Data Tanaman',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Tekan tombol + untuk menambahkan data.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              refreshData();
              await futureTanaman;
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: tanamanList.length,
              itemBuilder: (context, index) {
                final tanaman = tanamanList[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  color: Colors.white,
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: primaryGreen.withOpacity(0.12),
                              child: Icon(Icons.park, color: primaryGreen),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tanaman.namaTanaman,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 17,
                                    ),
                                  ),
                                  Text(
                                    tanaman.jenisTanaman,
                                    style: const TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  bukaForm(tanaman: tanaman);
                                } else if (value == 'hapus') {
                                  konfirmasiHapus(tanaman);
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem(
                                  value: 'hapus',
                                  child: Text('Hapus'),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const Divider(height: 25),

                        Text('Jumlah: ${tanaman.jumlah}'),
                        const SizedBox(height: 6),

                        Text('Lokasi: ${tanaman.lokasi}'),
                        const SizedBox(height: 6),

                        Text(
                          'Tanggal: ${DateFormat('dd-MM-yyyy').format(tanaman.tanggalPenanaman)}',
                        ),
                        const SizedBox(height: 10),

                        Chip(
                          label: Text(tanaman.kondisi),
                          backgroundColor: tanaman.kondisi == 'Sehat'
                              ? Colors.green.shade100
                              : Colors.orange.shade100,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => bukaForm(),
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}
