import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:dianauas/models/canteen_item.dart';
import 'package:dianauas/screens/pemesanan/form_pesan_screen.dart';
import 'package:dianauas/services/canteen_service.dart';

class DetailAlatScreen extends StatelessWidget {
  final CampingItem item;

  const DetailAlatScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7E6),
      body: CustomScrollView(
        slivers: [
          // App Bar dengan gambar
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: Colors.white,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withOpacity(0.4),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  item.imageUrl.isNotEmpty
                      ? Image.network(
                          CampingService.getRenderUrl(item.imageUrl),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _buildPlaceholder(item),
                        )
                      : _buildPlaceholder(item),
                  // Gradient overlay
                  DecoratedBox(
                    decoration: BoxDecoration(color: Colors.transparent),
                  ),
                ],
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and Price
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.nama,
                        style: GoogleFonts.poppins(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2B2D42),
                        ),
                      ).animate().fadeIn(duration: 400.ms, delay: 100.ms),
                      const SizedBox(height: 6),
                      Text(
                        '${formatter.format(item.hargaPerHari)} / porsi',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFF25C05),
                        ),
                      ).animate().fadeIn(duration: 400.ms, delay: 150.ms),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Modern Info Row
                  Row(
                    children: [
                      _buildModernInfoCard(
                        icon: Icons.inventory_2_rounded,
                        label: 'Stok',
                        value: '${item.stok} porsi',
                        bgColor: item.tersedia && item.stok > 0
                            ? Colors.green.shade50
                            : Colors.red.shade50,
                        iconColor: item.tersedia && item.stok > 0
                            ? Colors.green
                            : Colors.red,
                      ),
                      const SizedBox(width: 16),
                      _buildModernInfoCard(
                        icon: Icons.restaurant_menu_rounded,
                        label: 'Kategori',
                        value: item.kategori,
                        bgColor: const Color(0xFFF25C05).withOpacity(0.08),
                        iconColor: const Color(0xFFF25C05),
                      ),
                    ],
                  ).animate().fadeIn(duration: 400.ms, delay: 200.ms),

                  const SizedBox(height: 32),

                  // Deskripsi
                  Text(
                    'Deskripsi Menu',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2B2D42),
                    ),
                  ).animate().fadeIn(duration: 400.ms, delay: 250.ms),
                  const SizedBox(height: 12),
                  Text(
                    item.deskripsi,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: const Color(0xFF2B2D42).withOpacity(0.6),
                      height: 1.7,
                    ),
                  ).animate().fadeIn(duration: 400.ms, delay: 300.ms),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),

      // Bottom button
      bottomNavigationBar: _buildSewaButton(context),
    );
  }

  Widget _buildModernInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required Color bgColor,
    required Color iconColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.7),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFF2B2D42).withOpacity(0.6),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF2B2D42),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder(CampingItem item) {
    final Map<String, IconData> iconMap = {
      'Tenda': Icons.holiday_village_rounded,
      'Sleeping': Icons.hotel_rounded,
      'Masak': Icons.outdoor_grill_rounded,
      'Carrier': Icons.backpack_rounded,
      'Navigasi': Icons.flashlight_on_rounded,
    };
    return Container(
      color: const Color(0xFFFFF7E6),
      child: Icon(
        iconMap[item.kategori] ?? Icons.fastfood_rounded,
        size: 80,
        color: const Color(0xFFF25C05),
      ),
    );
  }

  Widget _buildSewaButton(BuildContext context) {
    final isAvailable = item.tersedia && item.stok > 0;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.1))),
      ),
      child: SizedBox(
        height: 56,
        child: ElevatedButton.icon(
          onPressed: isAvailable
              ? () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => FormSewaScreen(item: item)),
                  )
              : null,
          icon: Icon(
            isAvailable ? Icons.shopping_cart_rounded : Icons.remove_shopping_cart_rounded,
            color: isAvailable ? Colors.white : Colors.grey,
          ),
          label: Text(
            isAvailable ? 'Pesan Sekarang' : 'Menu Tidak Tersedia',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: isAvailable ? Colors.white : Colors.grey,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF25C05),
            disabledBackgroundColor: Colors.grey.shade200,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 0,
          ),
        ),
      ),
    );
  }
}
