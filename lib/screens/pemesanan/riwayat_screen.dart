import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:dianauas/models/pemesanan.dart';
import 'package:dianauas/services/canteen_service.dart';

class RiwayatScreen extends StatelessWidget {
  const RiwayatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final campingService = CampingService();

    // TabLayout P.10
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFFFF7E6),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Text(
            'Riwayat Pesanan',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF2B2D42),
            ),
          ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.2, end: 0),
          bottom: TabBar(
            indicatorColor: const Color(0xFFF25C05),
            labelColor: const Color(0xFFF25C05),
            unselectedLabelColor: const Color(0xFF2B2D42).withOpacity(0.5),
            labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            tabs: const [
              Tab(text: 'Berjalan'),
              Tab(text: 'Selesai'),
            ],
          ),
        ),
        body: StreamBuilder<List<Pemesanan>>(
          stream: campingService.streamPemesananUser(user?.uid ?? ''),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Error: ${snapshot.error}',
                  style: GoogleFonts.poppins(color: Colors.red.shade300),
                ),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFFF25C05)),
              );
            }

            final pemesananList = snapshot.data ?? [];

            final listBerjalan = pemesananList
                .where((p) => p.status == 'pending' || p.status == 'aktif')
                .toList();
            final listSelesai = pemesananList
                .where((p) => p.status == 'selesai' || p.status == 'dibatalkan')
                .toList();

            return TabBarView(
              children: [
                _buildListView(listBerjalan, campingService, true),
                _buildListView(listSelesai, campingService, false),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildListView(
    List<Pemesanan> list,
    CampingService service,
    bool isBerjalan,
  ) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_rounded,
              size: 70,
              color: const Color(0xFF2B2D42).withOpacity(0.15),
            ),
            const SizedBox(height: 16),
            Text(
              'Belum ada riwayat',
              style: GoogleFonts.poppins(
                color: const Color(0xFF2B2D42).withOpacity(0.4),
                fontSize: 15,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: list.length,
      itemBuilder: (context, i) {
        final p = list[i];
        return _buildPemesananCard(context, p, service, i)
            .animate()
            .fadeIn(duration: 400.ms, delay: (i * 80).ms)
            .slideX(begin: -0.1, end: 0);
      },
    );
  }

  Widget _buildPemesananCard(
    BuildContext context,
    Pemesanan p,
    CampingService service,
    int index,
  ) {
    final dateFormatter = DateFormat('dd MMM yyyy', 'id_ID');
    final currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    final statusColors = {
      'pending': const Color(0xFFFFB703),
      'aktif': const Color(0xFF40916C),
      'selesai': Colors.blue.shade400,
      'dibatalkan': const Color(0xFFD62828),
    };
    final statusIcons = {
      'pending': Icons.hourglass_empty_rounded,
      'aktif': Icons.check_circle_rounded,
      'selesai': Icons.done_all_rounded,
      'dibatalkan': Icons.cancel_rounded,
    };

    final statusColor = statusColors[p.status] ?? Colors.grey;
    final statusIcon = statusIcons[p.status] ?? Icons.info_rounded;

    return GestureDetector(
      // ContextMenu P.12
      onLongPressStart: (details) async {
        if (p.status != 'pending') return;

        final RenderBox overlay =
            Overlay.of(context).context.findRenderObject() as RenderBox;
        final result = await showMenu(
          context: context,
          position: RelativeRect.fromRect(
            details.globalPosition & const Size(40, 40),
            Offset.zero & overlay.size,
          ),
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          items: [
            PopupMenuItem(
              value: 'cancel',
              child: Row(
                children: [
                  const Icon(
                    Icons.cancel_outlined,
                    color: Color(0xFFD62828),
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Batalkan Pesanan',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFFD62828),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );

        if (result == 'cancel') {
          // Alert Dialog P.4
          final confirm = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                'Batalkan Pemesanan?',
                style: GoogleFonts.poppins(
                  color: const Color(0xFF2B2D42),
                  fontWeight: FontWeight.w700,
                ),
              ),
              content: Text(
                'Pemesanan ini akan dibatalkan dan stok dikembalikan.',
                style: GoogleFonts.poppins(
                  color: const Color(0xFF2B2D42).withOpacity(0.7),
                  fontSize: 13,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(
                    'Tidak',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF2B2D42).withOpacity(0.6),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(
                    'Ya, Batalkan',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFFD62828),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          );
          if (confirm == true) {
            await service.updateStatusPemesanan(p.id, 'dibatalkan');
          }
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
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
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      p.namaAlat,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF2B2D42),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: statusColor.withOpacity(0.15),
                      border: Border.all(color: statusColor.withOpacity(0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, size: 12, color: statusColor),
                        const SizedBox(width: 4),
                        Text(
                          p.status[0].toUpperCase() + p.status.substring(1),
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.category_rounded,
                    size: 14,
                    color: const Color(0xFF2B2D42).withOpacity(0.4),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    p.kategoriAlat,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: const Color(0xFFD62828),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.date_range_rounded,
                    size: 14,
                    color: const Color(0xFF2B2D42).withOpacity(0.4),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${dateFormatter.format(p.tanggalMulai)} → ${dateFormatter.format(p.tanggalSelesai)}',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: const Color(0xFF2B2D42).withOpacity(0.7),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 14,
                        color: const Color(0xFF2B2D42).withOpacity(0.4),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${p.totalHari} hari',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: const Color(0xFF2B2D42).withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    currencyFormatter.format(p.totalHarga),
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFD62828),
                    ),
                  ),
                ],
              ),
              if (p.status == 'pending') ...[
                const SizedBox(height: 8),
                Text(
                  '💡 Tahan (Long Press) pesanan ini untuk opsi batalkan.',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: const Color(0xFF2B2D42).withOpacity(0.4),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
