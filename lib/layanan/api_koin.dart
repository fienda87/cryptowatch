import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../model/koin.dart';

// kunci demo diisi saat build: --dart-define=CG_KEY=...
var kunciApi = const String.fromEnvironment('CG_KEY');

// header tambahan, kosong kalau kunci belum diisi
Map<String, String> get kepalaApi {
  if (kunciApi == '') {
    return {};
  }
  return {'x-cg-demo-api-key': kunciApi};
}

// ambil alamat, coba sekali lagi kalau server lagi error
Future<http.Response> ambilAlamat(String alamat) async {
  var respon = await http
      .get(Uri.parse(alamat), headers: kepalaApi)
      .timeout(Duration(seconds: 10));

  // 429 artinya kena batas, coba ulang malah nambah beban
  if (respon.statusCode >= 500) {
    await Future.delayed(Duration(seconds: 2));
    respon = await http
        .get(Uri.parse(alamat), headers: kepalaApi)
        .timeout(Duration(seconds: 10));
  }
  return respon;
}

// 50 koin teratas
var alamatApi =
    'https://api.coingecko.com/api/v3/coins/markets'
    '?vs_currency=usd&order=market_cap_desc&per_page=50&page=1'
    '&sparkline=false&price_change_percentage=24h';

// ambil koin dari api
Future<List<Koin>> ambilKoin() async {
  var respon = await ambilAlamat(alamatApi);

  if (respon.statusCode != 200) {
    throw 'server balas ${respon.statusCode}';
  }

  var data = jsonDecode(respon.body) as List;
  var hasil = <Koin>[];
  for (var item in data) {
    hasil.add(koinDariJson(item));
  }
  return hasil;
}

// deskripsi + ath dari api detail
Future<Map<String, dynamic>> ambilInfoKoin(String id) async {
  var alamat =
      'https://api.coingecko.com/api/v3/coins/$id'
      '?localization=false&tickers=false&community_data=false'
      '&developer_data=false';

  var respon = await ambilAlamat(alamat);

  if (respon.statusCode != 200) {
    throw 'server balas ${respon.statusCode}';
  }

  var data = jsonDecode(respon.body) as Map;
  var teks = (data['description']?['en'] ?? '').toString();

  // paragraf dipisah dulu, baru tag dibuang
  teks = teks.replaceAll(
    RegExp(r'</p>|<br\s*/?>', caseSensitive: false),
    '\n\n',
  );
  teks = teks.replaceAll(RegExp(r'<[^>]*>'), '');

  // rapihin spasi
  var baris = <String>[];
  for (var b in teks.split('\n')) {
    var bersih = b.replaceAll(RegExp(r'[ \t]+'), ' ').trim();
    if (bersih != '') {
      baris.add(bersih);
    }
  }

  var ath = ((data['market_data']?['ath']?['usd'] ?? 0) as num).toDouble();

  return {'deskripsi': baris.join('\n'), 'ath': ath};
}

// pesan galat yang enak dibaca
String pesanGalat(Object e) {
  var teks = e.toString();
  if (teks.contains('429')) {
    return 'Batas permintaan CoinGecko tercapai. Coba lagi sebentar.';
  }
  if (teks.contains('Timeout') ||
      teks.contains('Socket') ||
      teks.contains('host lookup')) {
    return 'Tidak ada koneksi internet.';
  }
  return 'Gagal memuat data. Coba lagi.';
}

// grafik disimpan 15 menit biar tidak ambil ulang tiap buka
Future<List<Titik>> grafikTersimpan(String id) async {
  var toko = await SharedPreferences.getInstance();
  var mentah = toko.getString('grafik_$id');
  if (mentah == null) {
    return [];
  }

  var isi = jsonDecode(mentah) as Map;
  var waktu = DateTime.fromMillisecondsSinceEpoch(
    (isi['waktu'] as num).toInt(),
  );
  if (DateTime.now().difference(waktu).inMinutes > 15) {
    return [];
  }

  var hasil = <Titik>[];
  for (var item in isi['titik'] as List) {
    var waktuTitik = DateTime.fromMillisecondsSinceEpoch(
      (item[0] as num).toInt(),
    );
    hasil.add(Titik(waktuTitik, (item[1] as num).toDouble()));
  }
  return hasil;
}

// simpan grafik ke perangkat
Future<void> simpanGrafik(String id, List<Titik> titik) async {
  var toko = await SharedPreferences.getInstance();
  var baris = <List<num>>[];
  for (var t in titik) {
    baris.add([t.waktu.millisecondsSinceEpoch, t.harga]);
  }

  var isi = {'waktu': DateTime.now().millisecondsSinceEpoch, 'titik': baris};
  await toko.setString('grafik_$id', jsonEncode(isi));
}

// buang grafik tersimpan, dipakai tombol coba lagi
Future<void> hapusGrafik(String id) async {
  var toko = await SharedPreferences.getInstance();
  await toko.remove('grafik_$id');
}

// titik harga buat grafik
Future<List<Titik>> ambilGrafik(String id, int hari) async {
  var alamat =
      'https://api.coingecko.com/api/v3/coins/$id/market_chart'
      '?vs_currency=usd&days=$hari';

  var respon = await ambilAlamat(alamat);

  if (respon.statusCode != 200) {
    throw 'server balas ${respon.statusCode}';
  }

  var data = jsonDecode(respon.body) as Map;
  var hasil = <Titik>[];
  for (var item in data['prices'] as List) {
    var waktu = DateTime.fromMillisecondsSinceEpoch((item[0] as num).toInt());
    var harga = (item[1] as num).toDouble();
    hasil.add(Titik(waktu, harga));
  }
  return hasil;
}
