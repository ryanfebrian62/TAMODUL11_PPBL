import 'tanaman_screen.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  final Color primaryGreen = const Color(0xFF168A55);
  final Color backgroundColor = const Color(0xFFF5F9F5);

  String get namaPengguna {
    final user = Supabase.instance.client.auth.currentUser;
    return user?.userMetadata?['nama_lengkap'] ?? 'Pengguna';
  }

  String get emailPengguna {
    return Supabase.instance.client.auth.currentUser?.email ?? '-';
  }

  Future<int> getTotalTanaman() async {
    try {
      final data = await Supabase.instance.client.from('tanaman').select('id');

      return data.length;
    } catch (e) {
      return 0;
    }
  }

  Future<void> logout() async {
    await Supabase.instance.client.auth.signOut();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      halamanBeranda(),
      halamanDataTanaman(),
      halamanProfil(),
    ];

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(child: pages[selectedIndex]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        selectedItemColor: primaryGreen,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.park_rounded),
            label: 'Data Tanaman',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget halamanBeranda() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: primaryGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.eco, color: Colors.white, size: 30),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SmartGreen',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Bersama Menjaga Lingkungan',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
              const Spacer(),
              IconButton(
                onPressed: () {
                  setState(() {});
                },
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),

          const SizedBox(height: 30),

          Text(
            'Halo, $namaPengguna!',
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          const Text(
            'Selamat datang di SmartGreen.',
            style: TextStyle(fontSize: 15, color: Colors.grey),
          ),

          const SizedBox(height: 25),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: primaryGreen,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.nature_people, color: Colors.white, size: 40),
                SizedBox(height: 15),
                Text(
                  'Wujudkan Kota yang Lebih Hijau',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Catat penanaman dan perawatan tanaman '
                  'untuk mendukung penghijauan kota.',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          const Text(
            'Ringkasan Data',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 15),

          FutureBuilder<int>(
            future: getTotalTanaman(),
            builder: (context, snapshot) {
              final total = snapshot.data ?? 0;

              return Row(
                children: [
                  Expanded(
                    child: kartuRingkasan(
                      'Total Tanaman',
                      snapshot.connectionState == ConnectionState.waiting
                          ? '...'
                          : total.toString(),
                      Icons.park,
                      Colors.green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: kartuRingkasan(
                      'Jenis Kegiatan',
                      '3',
                      Icons.eco,
                      Colors.orange,
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 28),

          const Text(
            'Manfaat Penghijauan',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 15),

          manfaatCard(
            Icons.air,
            'Udara Lebih Bersih',
            'Tanaman membantu meningkatkan kualitas udara.',
          ),

          manfaatCard(
            Icons.thermostat,
            'Mengurangi Suhu Kota',
            'Pepohonan membantu memberikan kesejukan.',
          ),

          manfaatCard(
            Icons.nature,
            'Lingkungan Lebih Asri',
            'Ruang hijau membuat lingkungan lebih nyaman.',
          ),
        ],
      ),
    );
  }

  Widget kartuRingkasan(
    String judul,
    String jumlah,
    IconData icon,
    Color warna,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: warna, size: 30),
          const SizedBox(height: 15),
          Text(
            jumlah,
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          Text(judul, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        ],
      ),
    );
  }

  Widget manfaatCard(IconData icon, String judul, String deskripsi) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: primaryGreen, size: 32),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  deskripsi,
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget halamanDataTanaman() {
    return const TanamanScreen();
  }

  Widget halamanProfil() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 35),

          CircleAvatar(
            radius: 50,
            backgroundColor: primaryGreen.withOpacity(0.12),
            child: Icon(Icons.person, size: 55, color: primaryGreen),
          ),

          const SizedBox(height: 20),

          Text(
            namaPengguna,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          Text(
            emailPengguna,
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),

          const SizedBox(height: 35),

          ListTile(
            leading: Icon(Icons.eco, color: primaryGreen),
            title: const Text('Tentang SmartGreen'),
            subtitle: const Text('Aplikasi informasi penghijauan kota'),
          ),

          const Spacer(),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: logout,
              icon: const Icon(Icons.logout),
              label: const Text('Keluar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
