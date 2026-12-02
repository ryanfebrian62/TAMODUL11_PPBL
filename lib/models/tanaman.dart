
class Tanaman {
  final String id;
  final String userId;
  final String namaTanaman;
  final String jenisTanaman;
  final int jumlah;
  final String lokasi;
  final DateTime tanggalPenanaman;
  final String kondisi;

  Tanaman({
    required this.id,
    required this.userId,
    required this.namaTanaman,
    required this.jenisTanaman,
    required this.jumlah,
    required this.lokasi,
    required this.tanggalPenanaman,
    required this.kondisi,
  });

  factory Tanaman.fromJson(Map<String, dynamic> json) {
    return Tanaman(
      id: json['id'].toString(),
      userId: json['user_id'].toString(),
      namaTanaman: json['nama_tanaman'] ?? '',
      jenisTanaman: json['jenis_tanaman'] ?? '',
      jumlah: json['jumlah'] ?? 0,
      lokasi: json['lokasi'] ?? '',
      tanggalPenanaman: DateTime.parse(
        json['tanggal_penanaman'],
      ),
      kondisi: json['kondisi'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama_tanaman': namaTanaman,
      'jenis_tanaman': jenisTanaman,
      'jumlah': jumlah,
      'lokasi': lokasi,
      'tanggal_penanaman':
          tanggalPenanaman.toIso8601String().split('T').first,
      'kondisi': kondisi,
    };
  }
}
