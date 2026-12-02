
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/tanaman.dart';

class TanamanService {
  final SupabaseClient supabase = Supabase.instance.client;

  // Mengambil seluruh data tanaman milik pengguna
  Future<List<Tanaman>> getTanaman() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Pengguna belum login');
    }

    final response = await supabase
        .from('tanaman')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    return (response as List)
        .map((item) => Tanaman.fromJson(item))
        .toList();
  }

  // Menambahkan data tanaman
  Future<void> tambahTanaman(Tanaman tanaman) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Pengguna belum login');
    }

    final data = tanaman.toJson();
    data['user_id'] = user.id;

    await supabase.from('tanaman').insert(data);
  }

  // Mengubah data tanaman
  Future<void> ubahTanaman(Tanaman tanaman) async {
    await supabase
        .from('tanaman')
        .update(tanaman.toJson())
        .eq('id', tanaman.id);
  }

  // Menghapus data tanaman
  Future<void> hapusTanaman(String id) async {
    await supabase
        .from('tanaman')
        .delete()
        .eq('id', id);
  }
}
