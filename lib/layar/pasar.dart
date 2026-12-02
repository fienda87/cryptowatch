import 'dart:async';

import 'package:flutter/material.dart';

import '../layanan/api_koin.dart';
import '../model/koin.dart';
import 'widgets/baris_koin.dart';
import 'widgets/kerangka_koin.dart';
import '../../theme/warna.dart';

class LayarPasar extends StatefulWidget {
  const LayarPasar({super.key});

  @override
  State<LayarPasar> createState() => _LayarPasarState();
}

class _LayarPasarState extends State<LayarPasar> {
  int pilih = 0; // 0 semua, 1 naik, 2 anjlok
  String cari = '';
  bool memuat = true;
  String galat = '';
  String galatRefresh = '';
  Timer? tundaCari;
  Timer? jamRefresh;

  @override
  void initState() {
    super.initState();
    muatKoin();
    // refresh tiap 5 menit
    jamRefresh = Timer.periodic(Duration(minutes: 5), (t) {
      if (daftarKoin.isNotEmpty) {
        muatKoin(paksa: true);
      }
    });
  }

  @override
  void dispose() {
    tundaCari?.cancel();
    jamRefresh?.cancel();
    super.dispose();
  }

  // ambil dari api

  Future<bool> muatKoin({bool paksa = false}) async {
    if (!paksa && daftarKoin.isNotEmpty) {
      setState(() {
        memuat = false;
        galat = '';
      });
      return true;
    }

    if (!paksa) {
      setState(() {
        memuat = true;
        galat = '';
      });
    }

    try {
      var data = await ambilKoin();
      setState(() {
        daftarKoin = data;
        memuat = false;
        galat = '';
        galatRefresh = '';
      });
      return true;
    } catch (e) {
      setState(() {
        memuat = false;
        galatRefresh = pesanGalat(e);
        // data lama dipakai
        if (daftarKoin.isEmpty) {
          galat = galatRefresh;
        }
      });
      return false;
    }
  }

  void bukaDetail(BuildContext context, Koin koin) {
    Navigator.pushNamed(context, '/detail', arguments: koin);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Pasar'),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(0.5),
          child: Container(height: 0.5, color: WarnaApp.pemisah),
        ),
      ),
      body: isi(context),
    );
  }

  Widget isi(BuildContext context) {
    if (memuat) {
      return ListView(
        padding: EdgeInsets.all(16),
        children: [for (var i = 0; i < 10; i++) KerangkaKoin()],
      );
    }

    if (galat != '') {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                galat,
                textAlign: TextAlign.center,
                style: TextStyle(color: WarnaApp.teksRedup),
              ),
            ),
            SizedBox(height: 12),
            GestureDetector(
              onTap: muatKoin,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: WarnaApp.aksen,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Coba lagi',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // saring
    var hasil = daftarKoin;
    if (pilih == 1) {
      hasil = daftarKoin.where((k) => k.perubahan24j > 0).toList();
      hasil.sort((a, b) => b.perubahan24j.compareTo(a.perubahan24j));
    } else if (pilih == 2) {
      hasil = daftarKoin.where((k) => k.perubahan24j < 0).toList();
      hasil.sort((a, b) => a.perubahan24j.compareTo(b.perubahan24j));
    }

    // cari
    if (cari != '') {
      var kata = cari.toLowerCase();
      hasil = hasil
          .where(
            (k) =>
                k.nama.toLowerCase().contains(kata) ||
                k.simbol.toLowerCase().contains(kata),
          )
          .toList();
    }

    // tarik buat refresh
    return RefreshIndicator(
      onRefresh: () async {
        var pesan = ScaffoldMessenger.of(context);
        var sukses = await muatKoin(paksa: true);
        if (!sukses) {
          pesan.showSnackBar(SnackBar(content: Text(galatRefresh)));
        }
      },
      child: ListView(
        physics: AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16, 4, 16, 16),
        children: [
          TextField(
            style: TextStyle(color: WarnaApp.teksUtama, fontSize: 14),
            onChanged: (teks) {
              // tunggu 300ms
              tundaCari?.cancel();
              tundaCari = Timer(Duration(milliseconds: 300), () {
                setState(() {
                  cari = teks.trim();
                });
              });
            },
            decoration: InputDecoration(
              hintText: 'Cari koin...',
              hintStyle: TextStyle(color: WarnaApp.teksRedup, fontSize: 14),
              prefixIcon: Icon(
                Icons.search,
                color: WarnaApp.teksRedup,
                size: 20,
              ),
              filled: true,
              fillColor: WarnaApp.permukaan,
              isDense: true,
              contentPadding: EdgeInsets.all(12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          SizedBox(height: 12),

          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _chip('Semua', 0),
                _chip('Naik', 1),
                _chip('Anjlok', 2),
              ],
            ),
          ),

          SizedBox(height: 16),
          Row(
            children: [
              Text(
                'Daftar koin',
                style: TextStyle(
                  color: WarnaApp.teksUtama,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Spacer(),
              GestureDetector(
                onTap: () async {
                  var pesan = ScaffoldMessenger.of(context);
                  var sukses = await muatKoin(paksa: true);
                  if (!sukses) {
                    pesan.showSnackBar(SnackBar(content: Text(galatRefresh)));
                  }
                },
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Center(
                    child: Container(
                      padding: EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: WarnaApp.permukaanTinggi,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.refresh,
                        size: 16,
                        color: WarnaApp.teksRedup,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),

          // list koin
          if (hasil.isEmpty)
            Padding(
              padding: EdgeInsets.only(top: 40),
              child: Center(
                child: Text(
                  cari == ''
                      ? 'Belum ada koin di filter ini'
                      : 'Koin tidak ketemu',
                  style: TextStyle(color: WarnaApp.teksRedup),
                ),
              ),
            ),
          for (var koin in hasil)
            GestureDetector(
              onTap: () {
                bukaDetail(context, koin);
              },
              child: BarisKoin(koin: koin),
            ),
        ],
      ),
    );
  }

  Widget _chip(String teks, int nomor) {
    var aktif = pilih == nomor;
    return GestureDetector(
      onTap: () {
        setState(() {
          pilih = nomor;
        });
      },
      child: Padding(
        padding: EdgeInsets.only(right: 8),
        child: SizedBox(
          height: 48,
          child: Center(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: aktif ? WarnaApp.aksen : WarnaApp.permukaan,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: aktif ? WarnaApp.aksen : WarnaApp.pemisah,
                ),
              ),
              child: Text(
                teks,
                style: TextStyle(
                  color: aktif ? Colors.black : WarnaApp.teksRedup,
                  fontSize: 13,
                  fontWeight: aktif ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
