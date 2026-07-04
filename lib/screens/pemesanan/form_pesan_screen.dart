import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:dianauas/models/canteen_item.dart';
import 'package:dianauas/models/pemesanan.dart';
import 'package:dianauas/services/canteen_service.dart';
import 'package:audioplayers/audioplayers.dart';

class FormSewaScreen extends StatefulWidget {
  final CampingItem item;

  const FormSewaScreen({super.key, required this.item});

  @override
  State<FormSewaScreen> createState() => _FormSewaScreenState();
}

class _FormSewaScreenState extends State<FormSewaScreen> {
  final _campingService = CampingService();
  DateTime? _tanggalMulai;
  DateTime? _tanggalSelesai;
  TimeOfDay? _waktuAmbil;
  String _metodePembayaran = 'Transfer Bank';
  bool _setujuSyarat = false;
  bool _isLoading = false;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  int get _totalHari {
    if (_tanggalMulai == null || _tanggalSelesai == null) return 0;
    return _tanggalSelesai!.difference(_tanggalMulai!).inDays;
  }

  double get _totalHarga => _totalHari * widget.item.hargaPerHari;

  final _dateFormatter = DateFormat('dd MMMM yyyy', 'id_ID');
  final _currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  Future<void> _pickDate(bool isMulai) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: isMulai
          ? (now)
          : (_tanggalMulai?.add(const Duration(days: 1)) ??
                now.add(const Duration(days: 1))),
      firstDate: isMulai ? now : (_tanggalMulai ?? now),
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFFF25C05),
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: Color(0xFF2B2D42),
          ),
          dialogBackgroundColor: Colors.white,
        ),
        child: child!,
      ),
    );

    if (picked != null) {
      setState(() {
        if (isMulai) {
          _tanggalMulai = picked;
          // Reset tanggal selesai jika sebelum tanggal mulai
          if (_tanggalSelesai != null && _tanggalSelesai!.isBefore(picked)) {
            _tanggalSelesai = null;
          }
        } else {
          _tanggalSelesai = picked;
        }
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFFF25C05),
            onSurface: Color(0xFF2B2D42),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _waktuAmbil = picked);
    }
  }

  Future<void> _konfirmasiSewa() async {
    if (_tanggalMulai == null || _tanggalSelesai == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Pilih tanggal sewa terlebih dahulu',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: const Color(0xFFE63946),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    if (_totalHari <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Tanggal selesai harus setelah tanggal mulai',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: const Color(0xFFE63946),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    if (_waktuAmbil == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Pilih waktu pengambilan terlebih dahulu',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: const Color(0xFFE63946),
        ),
      );
      return;
    }

    if (!_setujuSyarat) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Anda harus menyetujui syarat & ketentuan',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: const Color(0xFFE63946),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser!;
      final pemesanan = Pemesanan(
        id: '',
        userId: user.uid,
        userName: user.displayName ?? user.email ?? 'Unknown',
        userEmail: user.email ?? '',
        alatId: widget.item.id,
        namaAlat: widget.item.nama,
        kategoriAlat: widget.item.kategori,
        hargaPerHari: widget.item.hargaPerHari,
        tanggalMulai: _tanggalMulai!,
        tanggalSelesai: _tanggalSelesai!,
        totalHari: _totalHari,
        totalHarga: _totalHarga,
        status: 'pending',
        createdAt: DateTime.now(),
      );

      await _campingService.buatPemesanan(pemesanan);

      if (mounted) {
        // Mainkan suara sukses (P.13)
        try {
          await _audioPlayer.play(
            UrlSource(
              'https://actions.google.com/sounds/v1/cartoon/magic_chime_chord.ogg',
            ),
          );
        } catch (e) {
          debugPrint('Audio tidak didukung di browser ini: $e');
        }

        Navigator.pop(context);
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '🎉 Pemesanan berhasil dibuat!',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: const Color(0xFF2D6A4F),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal membuat pemesanan: $e',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: const Color(0xFFE63946),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7E6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF2B2D42),
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Form Pemesanan',
          style: GoogleFonts.poppins(
            color: const Color(0xFF2B2D42),
            fontWeight: FontWeight.w700,
            fontSize: 17,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Info alat
            _buildAlatCard().animate().fadeIn(duration: 400.ms, delay: 100.ms),
            const SizedBox(height: 24),

            // Pilih Tanggal
            Text(
              'Pilih Tanggal Sewa',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF2B2D42),
              ),
            ).animate().fadeIn(duration: 400.ms, delay: 150.ms),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _buildDatePicker(
                    'Mulai',
                    _tanggalMulai,
                    () => _pickDate(true),
                  ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDatePicker(
                    'Selesai',
                    _tanggalSelesai,
                    () => _pickDate(false),
                  ).animate().fadeIn(duration: 400.ms, delay: 250.ms),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Pilih Waktu
            _buildTimePicker().animate().fadeIn(
              duration: 400.ms,
              delay: 280.ms,
            ),
            const SizedBox(height: 24),

            // Metode Pembayaran (Radio Button)
            _buildMetodePembayaran().animate().fadeIn(
              duration: 400.ms,
              delay: 300.ms,
            ),
            const SizedBox(height: 24),

            // Ringkasan biaya
            if (_totalHari > 0)
              _buildRingkasan()
                  .animate()
                  .fadeIn(duration: 400.ms)
                  .slideY(begin: 0.2, end: 0),

            const SizedBox(height: 16),

            // Checkbox Syarat & Ketentuan
            _buildCheckbox().animate().fadeIn(duration: 400.ms, delay: 350.ms),
            const SizedBox(height: 32),

            // Tombol konfirmasi
            _buildKonfirmasiButton().animate().fadeIn(
              duration: 400.ms,
              delay: 400.ms,
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildAlatCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF25C05).withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 70,
              height: 70,
              child: widget.item.imageUrl.isNotEmpty
                  ? Image.network(
                      CampingService.getRenderUrl(widget.item.imageUrl),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholder(),
                    )
                  : _placeholder(),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.item.nama,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF2B2D42),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.item.kategori,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFFD62828),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_currencyFormatter.format(widget.item.hargaPerHari)} / hari',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2B2D42).withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() => Container(
    color: const Color(0xFFFFF7E6),
    child: const Icon(
      Icons.fastfood_rounded,
      color: Color(0xFFF25C05),
      size: 30,
    ),
  );

  Widget _buildDatePicker(String label, DateTime? date, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: Colors.white,
          border: Border.all(
            color: date != null
                ? const Color(0xFFF25C05).withOpacity(0.5)
                : Colors.grey.withOpacity(0.2),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: const Color(0xFF2B2D42).withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.calendar_today_rounded,
                  color: date != null
                      ? const Color(0xFFF25C05)
                      : const Color(0xFF2B2D42).withOpacity(0.3),
                  size: 16,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    date != null
                        ? _dateFormatter.format(date)
                        : 'Pilih tanggal',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: date != null
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: date != null
                          ? const Color(0xFF2B2D42)
                          : const Color(0xFF2B2D42).withOpacity(0.35),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimePicker() {
    return GestureDetector(
      onTap: _pickTime,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: Colors.white,
          border: Border.all(
            color: _waktuAmbil != null
                ? const Color(0xFFF25C05).withOpacity(0.5)
                : Colors.grey.withOpacity(0.2),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.access_time_rounded,
              color: _waktuAmbil != null
                  ? const Color(0xFFF25C05)
                  : const Color(0xFF2B2D42).withOpacity(0.3),
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Waktu Pengambilan',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFF2B2D42).withOpacity(0.5),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _waktuAmbil != null
                        ? _waktuAmbil!.format(context)
                        : 'Pilih Waktu (TimePicker)',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: _waktuAmbil != null
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: _waktuAmbil != null
                          ? const Color(0xFF2B2D42)
                          : const Color(0xFF2B2D42).withOpacity(0.35),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetodePembayaran() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pilih Metode Pembayaran',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF2B2D42),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.withOpacity(0.1)),
          ),
          child: Column(
            children: ['Transfer Bank', 'E-Wallet', 'Bayar Tunai di Toko'].map((
              metode,
            ) {
              return RadioListTile<String>(
                title: Text(
                  metode,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF2B2D42),
                    fontSize: 13,
                  ),
                ),
                value: metode,
                groupValue: _metodePembayaran,
                activeColor: const Color(0xFFF25C05),
                onChanged: (val) => setState(() => _metodePembayaran = val!),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildCheckbox() {
    return CheckboxListTile(
      title: Text(
        'Saya menyetujui syarat & ketentuan penyewaan (Checkbox)',
        style: GoogleFonts.poppins(
          color: const Color(0xFF2B2D42).withOpacity(0.8),
          fontSize: 12,
        ),
      ),
      value: _setujuSyarat,
      activeColor: const Color(0xFFF25C05),
      checkColor: Colors.white,
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      onChanged: (val) => setState(() => _setujuSyarat = val ?? false),
    );
  }

  Widget _buildRingkasan() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: const Color(0xFFF25C05).withOpacity(0.05),
        border: Border.all(color: const Color(0xFFF25C05).withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(
            'Ringkasan Biaya',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF2B2D42),
            ),
          ),
          const SizedBox(height: 16),
          _buildRingkasanRow(
            'Harga per hari',
            _currencyFormatter.format(widget.item.hargaPerHari),
          ),
          _buildRingkasanRow('Durasi sewa', '$_totalHari hari'),
          Divider(color: Colors.grey.withOpacity(0.2), height: 24),
          _buildRingkasanRow(
            'Total Biaya',
            _currencyFormatter.format(_totalHarga),
            isTotal: true,
          ),
        ],
      ),
    );
  }

  Widget _buildRingkasanRow(
    String label,
    String value, {
    bool isTotal = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: isTotal ? 15 : 13,
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
              color: isTotal
                  ? const Color(0xFF2B2D42)
                  : const Color(0xFF2B2D42).withOpacity(0.7),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: isTotal ? 16 : 13,
              fontWeight: FontWeight.w700,
              color: isTotal
                  ? const Color(0xFFD62828)
                  : const Color(0xFF2B2D42).withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKonfirmasiButton() {
    final canSubmit =
        _tanggalMulai != null &&
        _tanggalSelesai != null &&
        _totalHari > 0 &&
        _setujuSyarat &&
        _waktuAmbil != null;
    return SizedBox(
      height: 56,
      child: ElevatedButton.icon(
        onPressed: (_isLoading || !canSubmit) ? null : _konfirmasiSewa,
        icon: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.check_circle_rounded, color: Colors.white),
        label: Text(
          _isLoading ? 'Memproses...' : 'Konfirmasi Pemesanan',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: canSubmit
              ? const Color(0xFFF25C05)
              : Colors.grey.shade300,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
      ),
    );
  }
}
