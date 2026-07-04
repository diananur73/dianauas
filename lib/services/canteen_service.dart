import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:dianauas/models/canteen_item.dart';
import 'package:dianauas/models/pemesanan.dart';
import 'package:flutter/foundation.dart';

class CampingService {
  static String get baseUrl {
    if (kIsWeb &&
        (Uri.base.host == 'localhost' || Uri.base.host == '127.0.0.1')) {
      return 'http://${Uri.base.host}:8081/api';
    }
    return 'http://10.174.250.21:8081/api';
  }

  static String getRenderUrl(String url) {
    if (url.startsWith('http://10.174.250.21/') &&
        !url.startsWith('http://10.174.250.21:8081/')) {
      url = url.replaceFirst(
        'http://10.174.250.21/',
        'http://10.174.250.21:8081/',
      );
    }
    if (kIsWeb &&
        (Uri.base.host == 'localhost' || Uri.base.host == '127.0.0.1')) {
      return url.replaceAll('10.174.250.21', Uri.base.host);
    }
    return url;
  }

  static final StreamController<void> _refreshController =
      StreamController<void>.broadcast();

  static void notifyListeners() {
    _refreshController.add(null);
  }

  Stream<List<CampingItem>> streamAlatCamping({String? kategori}) async* {
    yield await _fetchAlatCamping(kategori);
    await for (final _ in _refreshController.stream) {
      yield await _fetchAlatCamping(kategori);
    }
  }

  Future<List<CampingItem>> _fetchAlatCamping(String? kategori) async {
    String url = '$baseUrl/menukantin';
    if (kategori != null && kategori.isNotEmpty && kategori != 'Semua') {
      url += '?kategori=$kategori';
    }

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        final items = data.map((e) => CampingItem.fromJson(e)).toList();
        items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return items;
      } else {
        throw Exception('Gagal memuat data');
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan koneksi: $e');
    }
  }

  /// UPLOAD IMAGE (Local Server)
  Future<String> uploadImage(List<int> bytes, String filename) async {
    final url = Uri.parse('$baseUrl/upload?filename=$filename');
    final response = await http.post(url, body: bytes);

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return data['url'] as String;
    } else {
      throw Exception('Gagal mengunggah gambar: ${response.body}');
    }
  }

  /// READ — Ambil satu alat by ID
  Future<CampingItem?> getAlatById(String id) async {
    final response = await http.get(Uri.parse('$baseUrl/menukantin/$id'));
    if (response.statusCode == 200) {
      return CampingItem.fromJson(jsonDecode(response.body));
    }
    return null;
  }

  /// CREATE — Tambah alat baru
  Future<String> tambahAlat(CampingItem item) async {
    final response = await http.post(
      Uri.parse('$baseUrl/menukantin'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(item.toJson()),
    );
    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      notifyListeners();
      return data['id'];
    }
    throw Exception('Gagal menambah menu');
  }

  /// UPDATE — Edit alat
  Future<void> updateAlat(CampingItem item) async {
    final response = await http.put(
      Uri.parse('$baseUrl/menukantin/${item.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(item.toJson()),
    );
    if (response.statusCode != 200) {
      throw Exception('Gagal update menu');
    }
    notifyListeners();
  }

  /// DELETE — Hapus alat
  Future<void> deleteAlat(String id) async {
    final response = await http.delete(Uri.parse('$baseUrl/menukantin/$id'));
    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus menu');
    }
    notifyListeners();
  }

  // ============================================================
  // CRUD - PEMESANAN
  // ============================================================

  /// CREATE — Buat pemesanan baru
  Future<String> buatPemesanan(Pemesanan pemesanan) async {
    final response = await http.post(
      Uri.parse('$baseUrl/pemesanan'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(pemesanan.toJson()),
    );
    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      notifyListeners();
      return data['id'];
    }
    throw Exception('Gagal membuat pesanan');
  }

  /// READ — Stream pemesanan by userId
  Stream<List<Pemesanan>> streamPemesananUser(String userId) async* {
    yield await _fetchPemesananUser(userId);
    await for (final _ in _refreshController.stream) {
      yield await _fetchPemesananUser(userId);
    }
  }

  Future<List<Pemesanan>> _fetchPemesananUser(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/pemesanan?userId=$userId'),
      );
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        final items = data.map((e) => Pemesanan.fromJson(e)).toList();
        items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return items;
      } else {
        throw Exception('Gagal memuat pesanan');
      }
    } catch (e) {
      throw Exception('Error koneksi ke API: $e');
    }
  }

  /// READ — Semua pemesanan (untuk admin)
  Stream<List<Pemesanan>> streamSemuaPemesanan() async* {
    yield await _fetchSemuaPemesanan();
    await for (final _ in _refreshController.stream) {
      yield await _fetchSemuaPemesanan();
    }
  }

  Future<List<Pemesanan>> _fetchSemuaPemesanan() async {
    final response = await http.get(Uri.parse('$baseUrl/pemesanan'));
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      final items = data.map((e) => Pemesanan.fromJson(e)).toList();
      items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return items;
    } else {
      throw Exception('Gagal memuat semua pesanan');
    }
  }

  /// UPDATE — Update status pemesanan
  Future<void> updateStatusPemesanan(String id, String status) async {
    final response = await http.put(
      Uri.parse('$baseUrl/pemesanan/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'status': status}),
    );
    if (response.statusCode != 200) {
      throw Exception('Gagal update status pesanan');
    }
    notifyListeners();
  }

  /// DELETE — Hapus pemesanan
  Future<void> deletePemesanan(String id) async {
    final response = await http.delete(Uri.parse('$baseUrl/pemesanan/$id'));
    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus pesanan');
    }
    notifyListeners();
  }

  Future<void> seedDataAwal() async {}
}
