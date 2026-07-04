class CampingItem {
  final String id;
  final String nama;
  final String kategori;
  final double hargaPerHari;
  final int stok;
  final String deskripsi;
  final String imageUrl;
  final bool tersedia;
  final DateTime createdAt;

  CampingItem({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.hargaPerHari,
    required this.stok,
    required this.deskripsi,
    required this.imageUrl,
    required this.tersedia,
    required this.createdAt,
  });

  factory CampingItem.fromJson(Map<String, dynamic> json) {
    return CampingItem(
      id: json['id'] ?? '',
      nama: json['nama'] ?? '',
      kategori: json['kategori'] ?? '',
      hargaPerHari: (json['hargaPerHari'] ?? 0).toDouble(),
      stok: (json['stok'] ?? 0).toInt(),
      deskripsi: json['deskripsi'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      tersedia: json['tersedia'] ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'kategori': kategori,
      'hargaPerHari': hargaPerHari,
      'stok': stok,
      'deskripsi': deskripsi,
      'imageUrl': imageUrl,
      'tersedia': tersedia,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  CampingItem copyWith({
    String? id,
    String? nama,
    String? kategori,
    double? hargaPerHari,
    int? stok,
    String? deskripsi,
    String? imageUrl,
    bool? tersedia,
    DateTime? createdAt,
  }) {
    return CampingItem(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      kategori: kategori ?? this.kategori,
      hargaPerHari: hargaPerHari ?? this.hargaPerHari,
      stok: stok ?? this.stok,
      deskripsi: deskripsi ?? this.deskripsi,
      imageUrl: imageUrl ?? this.imageUrl,
      tersedia: tersedia ?? this.tersedia,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
