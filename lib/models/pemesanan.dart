class Pemesanan {
  final String id;
  final String userId;
  final String userName;
  final String userEmail;
  final String alatId;
  final String namaAlat;
  final String kategoriAlat;
  final double hargaPerHari;
  final DateTime tanggalMulai;
  final DateTime tanggalSelesai;
  final int totalHari;
  final double totalHarga;
  final String status; // pending | aktif | selesai | dibatalkan
  final DateTime createdAt;

  Pemesanan({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.alatId,
    required this.namaAlat,
    required this.kategoriAlat,
    required this.hargaPerHari,
    required this.tanggalMulai,
    required this.tanggalSelesai,
    required this.totalHari,
    required this.totalHarga,
    required this.status,
    required this.createdAt,
  });

  factory Pemesanan.fromJson(Map<String, dynamic> json) {
    return Pemesanan(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      userEmail: json['userEmail'] ?? '',
      alatId: json['alatId'] ?? '',
      namaAlat: json['namaAlat'] ?? '',
      kategoriAlat: json['kategoriAlat'] ?? '',
      hargaPerHari: (json['hargaPerHari'] ?? 0).toDouble(),
      tanggalMulai: DateTime.parse(json['tanggalMulai']),
      tanggalSelesai: DateTime.parse(json['tanggalSelesai']),
      totalHari: (json['totalHari'] ?? 0).toInt(),
      totalHarga: (json['totalHarga'] ?? 0).toDouble(),
      status: json['status'] ?? 'pending',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'alatId': alatId,
      'namaAlat': namaAlat,
      'kategoriAlat': kategoriAlat,
      'hargaPerHari': hargaPerHari,
      'tanggalMulai': tanggalMulai.toIso8601String(),
      'tanggalSelesai': tanggalSelesai.toIso8601String(),
      'totalHari': totalHari,
      'totalHarga': totalHarga,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
