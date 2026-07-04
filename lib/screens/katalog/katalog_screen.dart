import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:dianauas/models/canteen_item.dart';
import 'package:dianauas/screens/katalog/detail_menu_screen.dart';
import 'package:dianauas/screens/katalog/form_menu_screen.dart';
import 'package:dianauas/services/canteen_service.dart';

class KatalogScreen extends StatefulWidget {
  const KatalogScreen({super.key});

  @override
  State<KatalogScreen> createState() => _KatalogScreenState();
}

class _KatalogScreenState extends State<KatalogScreen> {
  final _campingService = CampingService();
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7E6),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchBar(),
            Expanded(child: _buildKatalogList()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
      builder: (context, snapshot) {
        final user = snapshot.data ?? FirebaseAuth.instance.currentUser;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, ${user?.displayName ?? 'Foodie'} 👋',
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        color: const Color(0xFF2B2D42).withOpacity(0.6),
                      ),
                    ),
                    Text(
                      'Mau pesan apa hari ini?',
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF2B2D42),
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FormAlatScreen()),
                ),
                child: Container(
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF25C05),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.add_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Tambah',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFF25C05),
                ),
                child: const Icon(
                  Icons.fastfood_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ],
          ),
        ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.2, end: 0);
      },
    );
  }

  Widget _buildSearchBar() {
    final List<String> _kKataKunci = [
      'Nasi Goreng',
      'Ayam Bakar',
      'Mie Rebus',
      'Es Teh',
      'Kopi',
      'Gorengan',
      'Soto',
      'Bakso',
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Autocomplete<String>(
        optionsBuilder: (TextEditingValue textEditingValue) {
          if (textEditingValue.text.isEmpty) {
            return const Iterable<String>.empty();
          }
          return _kKataKunci.where((String option) {
            return option.toLowerCase().contains(
              textEditingValue.text.toLowerCase(),
            );
          });
        },
        onSelected: (String selection) {
          setState(() => _searchQuery = selection.toLowerCase());
        },
        fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
          return TextField(
            controller: controller,
            focusNode: focusNode,
            style: GoogleFonts.poppins(
              color: const Color(0xFF2B2D42),
              fontSize: 14,
            ),
            onChanged: (val) =>
                setState(() => _searchQuery = val.toLowerCase()),
            decoration: InputDecoration(
              hintText: 'Cari menu apa? Klik disini...',
              hintStyle: GoogleFonts.poppins(
                color: const Color(0xFF2B2D42).withOpacity(0.4),
                fontSize: 14,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: Color(0xFFF25C05),
                size: 20,
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        color: const Color(0xFF2B2D42).withOpacity(0.5),
                        size: 18,
                      ),
                      onPressed: () {
                        controller.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.grey.withOpacity(0.2)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.grey.withOpacity(0.2)),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
            ),
          );
        },
        optionsViewBuilder: (context, onSelected, options) {
          return Align(
            alignment: Alignment.topLeft,
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: MediaQuery.of(context).size.width - 40,
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFF25C05).withOpacity(0.5),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFF25C05).withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  itemCount: options.length,
                  itemBuilder: (context, index) {
                    final String option = options.elementAt(index);
                    return ListTile(
                      title: Text(
                        option,
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF2B2D42),
                          fontSize: 13,
                        ),
                      ),
                      onTap: () => onSelected(option),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    ).animate().fadeIn(duration: 500.ms, delay: 100.ms);
  }

  Widget _buildKatalogList() {
    return StreamBuilder<List<CampingItem>>(
      stream: _campingService.streamAlatCamping(kategori: null),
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

        var items = snapshot.data ?? [];

        // Filter search
        if (_searchQuery.isNotEmpty) {
          items = items
              .where(
                (item) =>
                    item.nama.toLowerCase().contains(_searchQuery) ||
                    item.kategori.toLowerCase().contains(_searchQuery),
              )
              .toList();
        }

        if (items.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.search_off_rounded,
                  size: 60,
                  color: const Color(0xFF2B2D42).withOpacity(0.2),
                ),
                const SizedBox(height: 12),
                Text(
                  'Belum ada menu',
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF2B2D42).withOpacity(0.4),
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.75,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: items.length,
          itemBuilder: (context, i) {
            return _buildAlatCard(items[i], i)
                .animate()
                .fadeIn(duration: 400.ms, delay: (i * 60).ms)
                .slideY(begin: 0.2, end: 0);
          },
        );
      },
    );
  }

  Widget _buildAlatCard(CampingItem item, int index) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DetailAlatScreen(item: item)),
      ),
      child: Container(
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    item.imageUrl.isNotEmpty
                        ? Image.network(
                            CampingService.getRenderUrl(item.imageUrl),
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                _buildImagePlaceholder(item),
                          )
                        : _buildImagePlaceholder(item),
                    // Status badge
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: item.tersedia && item.stok > 0
                              ? const Color(0xFFF25C05)
                              : const Color(0xFFE63946),
                        ),
                        child: Text(
                          item.tersedia && item.stok > 0 ? 'Tersedia' : 'Habis',
                          style: GoogleFonts.poppins(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Info
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            color: const Color(0xFFF25C05).withOpacity(0.15),
                          ),
                          child: Text(
                            item.kategori,
                            style: GoogleFonts.poppins(
                              fontSize: 9,
                              color: const Color(0xFFD62828),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.nama,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2B2D42),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            '${formatter.format(item.hargaPerHari)}/hari',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFD62828),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // Edit/Delete buttons
                        Row(
                          children: [
                            _buildIconBtn(Icons.edit_rounded, () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => FormAlatScreen(item: item),
                                ),
                              );
                            }),
                            const SizedBox(width: 4),
                            _buildIconBtn(
                              Icons.delete_rounded,
                              () => _confirmDelete(item),
                              color: const Color(0xFFE63946),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder(CampingItem item) {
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
        size: 48,
        color: const Color(0xFFF25C05),
      ),
    );
  }

  Widget _buildIconBtn(IconData icon, VoidCallback onTap, {Color? color}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          color: (color ?? const Color(0xFF2B2D42)).withOpacity(0.08),
        ),
        child: Icon(
          icon,
          size: 14,
          color: color ?? const Color(0xFF2B2D42).withOpacity(0.6),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(CampingItem item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Hapus Menu?',
          style: GoogleFonts.poppins(
            color: const Color(0xFF2B2D42),
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus "${item.nama}"?',
          style: GoogleFonts.poppins(
            color: const Color(0xFF2B2D42).withOpacity(0.7),
            fontSize: 13,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Batal',
              style: GoogleFonts.poppins(
                color: const Color(0xFF2B2D42).withOpacity(0.6),
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Hapus',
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
      await _campingService.deleteAlat(item.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${item.nama} berhasil dihapus',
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
    }
  }
}
