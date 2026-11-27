import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../layanan/auth.dart';
import '../model/koin.dart';
import '../../theme/warna.dart';

class LayarPengaturan extends StatefulWidget {
  LayarPengaturan({super.key});

  @override
  State<LayarPengaturan> createState() => _LayarPengaturanState();
}

class _LayarPengaturanState extends State<LayarPengaturan> {
  String nama = '';
  String email = '';
  bool ubah = false;
  var kontrolNama = TextEditingController();

  @override
  void initState() {
    super.initState();
    muatProfil();
  }

  // nama di hp + firestore
  void muatProfil() async {
    var toko = await SharedPreferences.getInstance();
    var user = FirebaseAuth.instance.currentUser;
    var namaAwal = toko.getString('nama') ?? '';

    // nama kosong, pakai bagian depan email
    if (namaAwal.trim() == '') {
      var mail = user?.email ?? '';
      if (mail.contains('@')) {
        namaAwal = mail.split('@')[0];
      }
    }

    if (!mounted) {
      return;
    }
    setState(() {
      nama = namaAwal;
      email = user?.email ?? '';
    });

    var dariAwan = await ambilNamaAwan();
    if (!mounted || dariAwan == '') {
      return;
    }
    setState(() {
      nama = dariAwan;
    });
  }

  void simpanNama(String isi) async {
    var toko = await SharedPreferences.getInstance();
    await toko.setString('nama', isi);
    await simpanNamaAwan(isi);
  }

  // hapus akun, semua data ikut hilang
  void konfirmasiHapus() async {
    var pesan = ScaffoldMessenger.of(context);
    var setuju = await showDialog(
      context: context,
      builder: (c) {
        return AlertDialog(
          title: Text('Hapus akun?'),
          content: Text('Akun, nama, dan pantauanmu dihapus permanen.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(c, false);
              },
              child: Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(c, true);
              },
              child: Text('Hapus', style: TextStyle(color: WarnaApp.rugi)),
            ),
          ],
        );
      },
    );

    if (setuju != true) {
      return;
    }

    var galat = await hapusAkun();
    if (galat != '') {
      pesan.showSnackBar(SnackBar(content: Text(galat)));
      return;
    }

    var toko = await SharedPreferences.getInstance();
    await toko.clear();
    favorit = {};
    versiFavorit.value = versiFavorit.value + 1;
  }

  String inisial() {
    if (nama.trim().isEmpty) {
      return '?';
    }
    return nama.trim()[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: WarnaApp.permukaan,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: WarnaApp.pemisah, width: 0.5),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: WarnaApp.permukaanTinggi,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        inisial(),
                        style: TextStyle(
                          color: WarnaApp.aksen,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nama.isEmpty ? '-' : nama,
                          style: TextStyle(
                            color: WarnaApp.teksUtama,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          email == '' ? 'belum masuk' : email,
                          style: TextStyle(
                            color: WarnaApp.teksRedup,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: WarnaApp.permukaan,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: WarnaApp.pemisah, width: 0.5),
              ),
              child: Column(
                children: [
                  if (ubah)
                    Padding(
                      padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: TextField(
                        controller: kontrolNama,
                        style: TextStyle(color: WarnaApp.teksUtama),
                        decoration: InputDecoration(labelText: 'Nama'),
                      ),
                    ),
                  GestureDetector(
                    onTap: () {
                      if (ubah) {
                        setState(() {
                          nama = kontrolNama.text;
                          ubah = false;
                        });
                        simpanNama(nama);
                      } else {
                        kontrolNama.text = nama;
                        setState(() {
                          ubah = true;
                        });
                      }
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            ubah ? Icons.check : Icons.edit_outlined,
                            size: 22,
                            color: WarnaApp.teksUtama,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              ubah ? 'Simpan nama' : 'Ubah nama',
                              style: TextStyle(color: WarnaApp.teksUtama),
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            size: 20,
                            color: WarnaApp.teksRedup,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: WarnaApp.permukaan,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: WarnaApp.pemisah, width: 0.5),
              ),
              child: GestureDetector(
                onTap: konfirmasiHapus,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Icon(
                        Icons.delete_forever_outlined,
                        size: 22,
                        color: WarnaApp.rugi,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Hapus akun',
                          style: TextStyle(color: WarnaApp.rugi),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        size: 20,
                        color: WarnaApp.teksRedup,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: WarnaApp.permukaan,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: WarnaApp.pemisah, width: 0.5),
              ),

              child: GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (c) {
                      return AlertDialog(
                        title: Text('Keluar?'),
                        content: Text(
                          'Kamu harus masuk lagi untuk membuka app.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(c);
                            },
                            child: Text('Batal'),
                          ),
                          TextButton(
                            onPressed: () async {
                              Navigator.pop(c);
                              await keluarFirebase();
                            },
                            child: Text(
                              'Keluar',
                              style: TextStyle(color: WarnaApp.rugi),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Icon(Icons.logout, size: 22, color: WarnaApp.rugi),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Keluar',
                          style: TextStyle(color: WarnaApp.rugi),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        size: 20,
                        color: WarnaApp.teksRedup,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: WarnaApp.permukaan,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: WarnaApp.pemisah, width: 0.5),
              ),
              child: GestureDetector(
                onTap: () {
                  showLicensePage(
                    context: context,
                    applicationName: 'CryptoWatch',
                    applicationVersion: '1.0.1',
                    applicationLegalese: 'Data harga dari CoinGecko API',
                  );
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Icon(
                        Icons.description_outlined,
                        size: 22,
                        color: WarnaApp.teksUtama,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Lisensi',
                          style: TextStyle(color: WarnaApp.teksUtama),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        size: 20,
                        color: WarnaApp.teksRedup,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 24),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CryptoWatch v1.0.0',
                  style: TextStyle(color: WarnaApp.teksRedup, fontSize: 12),
                ),
                SizedBox(height: 4),
                Text(
                  'Data harga dari CoinGecko API',
                  style: TextStyle(color: WarnaApp.teksRedup, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
