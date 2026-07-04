import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:dianauas/screens/auth/login_screen.dart';
import 'package:dianauas/services/auth_service.dart';
import 'package:dianauas/services/canteen_service.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  final authService = AuthService();
  final MapController _mapController = MapController();
  double _currentZoom = 15.0;

  void _zoomIn() {
    setState(() {
      _currentZoom += 1.0;
      _mapController.move(_mapController.camera.center, _currentZoom);
    });
  }

  void _zoomOut() {
    setState(() {
      _currentZoom -= 1.0;
      _mapController.move(_mapController.camera.center, _currentZoom);
    });
  }

  Future<void> _editProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    final nameController = TextEditingController(text: user?.displayName ?? '');

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Edit Profil',
          style: GoogleFonts.poppins(
            color: const Color(0xFF2B2D42),
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: GoogleFonts.poppins(color: const Color(0xFF2B2D42)),
              decoration: InputDecoration(
                labelText: 'Nama Lengkap',
                labelStyle: GoogleFonts.poppins(
                  color: const Color(0xFF2B2D42).withOpacity(0.5),
                ),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey.withOpacity(0.3)),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFF25C05)),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Batal',
              style: GoogleFonts.poppins(
                color: const Color(0xFF2B2D42).withOpacity(0.6),
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              if (nameController.text.trim().isNotEmpty) {
                await user?.updateDisplayName(nameController.text.trim());
                setState(() {}); // Refresh UI
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(
              'Simpan',
              style: GoogleFonts.poppins(
                color: const Color(0xFFF25C05),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7E6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Profil Saya',
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF2B2D42),
          ),
        ),
        actions: [
          // OptionMenu P.12
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.more_vert_rounded,
              color: const Color(0xFF2B2D42),
            ),
            color: Colors.white,
            onSelected: (value) {
              if (value == 'settings') {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Fitur Pengaturan Belum tersedia',
                      style: GoogleFonts.poppins(),
                    ),
                  ),
                );
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    const Icon(
                      Icons.settings_rounded,
                      color: const Color(0xFF2B2D42),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Pengaturan',
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF2B2D42),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'about',
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_rounded,
                      color: const Color(0xFF2B2D42),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Tentang',
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF2B2D42),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                _buildAvatar(user).animate().fadeIn(duration: 500.ms),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              user?.displayName ?? 'Camper',
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF2B2D42),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          GestureDetector(
                            onTap: _editProfile,
                            child: const Icon(
                              Icons.edit_rounded,
                              color: Color(0xFFF25C05),
                              size: 18,
                            ),
                          ),
                        ],
                      ).animate().fadeIn(duration: 500.ms, delay: 100.ms),
                      const SizedBox(height: 2),
                      Text(
                        user?.email ?? '',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: const Color(0xFF2B2D42).withOpacity(0.5),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ).animate().fadeIn(duration: 500.ms, delay: 150.ms),
                      const SizedBox(height: 4),
                      Text(
                        'NIM: 221011400000',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFF25C05),
                        ),
                      ).animate().fadeIn(duration: 500.ms, delay: 180.ms),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Info cards
            _buildInfoSection(
              user,
            ).animate().fadeIn(duration: 500.ms, delay: 200.ms),
            const SizedBox(height: 24),

            // Map Section (P.14 OpenStreetMaps)
            _buildMapSection().animate().fadeIn(
              duration: 500.ms,
              delay: 250.ms,
            ),
            const SizedBox(height: 24),

            // Menu items
            _buildMenuSection(
              context,
            ).animate().fadeIn(duration: 500.ms, delay: 300.ms),
            const SizedBox(height: 24),

            // Logout button
            _buildLogoutButton(
              context,
            ).animate().fadeIn(duration: 500.ms, delay: 400.ms),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildMapSection() {
    const latLng = LatLng(-6.3458, 106.7408);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  color: Color(0xFFF25C05),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Lokasi Kantin Kampus',
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF2B2D42),
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
            child: SizedBox(
              height: 200,
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: latLng,
                      initialZoom: _currentZoom,
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag
                            .none, // Disable all gestures to prevent freeze
                      ),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.dianauas',
                      ),
                      const MarkerLayer(
                        markers: [
                          Marker(
                            point: latLng,
                            width: 40,
                            height: 40,
                            child: Icon(
                              Icons.location_pin,
                              color: Color(0xFFE63946),
                              size: 40,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: Column(
                      children: [
                        FloatingActionButton.small(
                          heroTag: 'zoomInBtn',
                          backgroundColor: Colors.white,
                          onPressed: _zoomIn,
                          child: const Icon(
                            Icons.add_rounded,
                            color: Color(0xFFF25C05),
                          ),
                        ),
                        const SizedBox(height: 8),
                        FloatingActionButton.small(
                          heroTag: 'zoomOutBtn',
                          backgroundColor: Colors.white,
                          onPressed: _zoomOut,
                          child: const Icon(
                            Icons.remove_rounded,
                            color: Color(0xFFF25C05),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(User? user) {
    final name = user?.displayName ?? user?.email ?? 'U';
    final initials = name.isNotEmpty
        ? name.trim().split(' ').map((w) => w[0]).take(2).join().toUpperCase()
        : 'U';
    final hasPhoto = user?.photoURL != null && user!.photoURL!.isNotEmpty;

    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFF25C05),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF25C05).withOpacity(0.4),
            blurRadius: 24,
            spreadRadius: 4,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: hasPhoto
          ? Image.network(
              CampingService.getRenderUrl(user!.photoURL!),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Center(
                  child: Icon(
                    Icons.person_rounded,
                    size: 36,
                    color: Colors.white,
                  ),
                );
              },
            )
          : const Center(
              child: Icon(Icons.person_rounded, size: 36, color: Colors.white),
            ),
    );
  }

  Widget _buildInfoSection(User? user) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.restaurant_menu_rounded,
                color: Color(0xFFF25C05),
              ),
              const SizedBox(width: 8),
              Text(
                'Kantin Kampus',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF2B2D42),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Ini adalah Aplikasi Kantin Kampus.\nNikmati kemudahan memesan makanan favoritmu tanpa antre panjang!',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF2B2D42).withOpacity(0.7),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuSection(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          _buildMenuItem(
            icon: Icons.security_rounded,
            label: 'Kebijakan Privasi',
            onTap: () {},
          ),
          Divider(color: Colors.grey.withOpacity(0.1), height: 1),
          _buildMenuItem(
            icon: Icons.help_outline_rounded,
            label: 'Bantuan & Dukungan',
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: const Color(0xFFF25C05).withOpacity(0.15),
        ),
        child: Icon(icon, color: const Color(0xFFF25C05), size: 18),
      ),
      title: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 14,
          color: const Color(0xFF2B2D42),
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: const Color(0xFF2B2D42).withOpacity(0.3),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton.icon(
        onPressed: () async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                'Keluar?',
                style: GoogleFonts.poppins(
                  color: const Color(0xFF2B2D42),
                  fontWeight: FontWeight.w700,
                ),
              ),
              content: Text(
                'Anda akan keluar dari akun ini.',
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
                    'Keluar',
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
            await authService.signOut();
            if (context.mounted) {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            }
          }
        },
        icon: const Icon(Icons.logout_rounded, color: Color(0xFFD62828)),
        label: Text(
          'Keluar dari Akun',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: const Color(0xFFD62828),
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: const Color(0xFFD62828).withOpacity(0.5)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}
