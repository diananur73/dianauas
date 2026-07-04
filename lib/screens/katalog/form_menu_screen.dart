import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dianauas/models/canteen_item.dart';
import 'package:dianauas/services/canteen_service.dart';
import 'package:dianauas/widgets/custom_text_field.dart';
import 'package:image_picker/image_picker.dart';

class FormAlatScreen extends StatefulWidget {
  final CampingItem? item;

  const FormAlatScreen({super.key, this.item});

  @override
  State<FormAlatScreen> createState() => _FormAlatScreenState();
}

class _FormAlatScreenState extends State<FormAlatScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _hargaController = TextEditingController();
  final _stokController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _campingService = CampingService();

  String _selectedKategori = 'Makanan';
  bool _tersedia = true;
  bool _isLoading = false;
  bool get _isEditing => widget.item != null;

  final List<String> _kategoriList = ['Makanan', 'Minuman'];

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final item = widget.item!;
      _namaController.text = item.nama;
      _hargaController.text = item.hargaPerHari.toStringAsFixed(0);
      _stokController.text = item.stok.toString();
      _deskripsiController.text = item.deskripsi;
      _imageUrlController.text = item.imageUrl;
      _selectedKategori = item.kategori;
      _tersedia = item.tersedia;
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _hargaController.dispose();
    _stokController.dispose();
    _deskripsiController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final item = CampingItem(
        id: widget.item?.id ?? '',
        nama: _namaController.text.trim(),
        kategori: _selectedKategori,
        hargaPerHari: double.parse(_hargaController.text.replaceAll('.', '')),
        stok: int.parse(_stokController.text),
        deskripsi: _deskripsiController.text.trim(),
        imageUrl: _imageUrlController.text.trim(),
        tersedia: _tersedia,
        createdAt: widget.item?.createdAt ?? DateTime.now(),
      );

      if (_isEditing) {
        await _campingService.updateAlat(item);
      } else {
        await _campingService.tambahAlat(item);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? 'Menu berhasil diperbarui!'
                  : 'Menu berhasil ditambahkan!',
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
            content: Text('Error: $e', style: GoogleFonts.poppins()),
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
          _isEditing ? 'Edit Menu' : 'Tambah Menu',
          style: GoogleFonts.poppins(
            color: const Color(0xFF2B2D42),
            fontWeight: FontWeight.w700,
            fontSize: 17,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Preview gambar
              if (_imageUrlController.text.isNotEmpty) _buildImagePreview(),

              const SizedBox(height: 20),

              CustomTextField(
                controller: _namaController,
                label: 'Nama Menu Makanan',
                hint: 'masukan menu baru',
                prefixIcon: Icons.holiday_village_rounded,
                validator: (v) => v!.isEmpty ? 'Data tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),

              // Kategori Dropdown
              _buildKategoriDropdown(),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _hargaController,
                label: 'Harga per Porsi (Rp)',
                hint: 'masukan harga',
                prefixIcon: Icons.payments_rounded,
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v!.isEmpty) return 'Harga tidak boleh kosong';
                  if (double.tryParse(v) == null)
                    return 'Format harga tidak valid';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _stokController,
                label: 'Jumlah Stok',
                hint: 'masukan jumlah stok',
                prefixIcon: Icons.inventory_2_rounded,
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v!.isEmpty) return 'Data tidak boleh kosong';
                  if (int.tryParse(v) == null)
                    return 'Format data harus berupa angka';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _deskripsiController,
                label: 'Deskripsi',
                hint: 'masukkan deskripsi menu',
                prefixIcon: Icons.description_rounded,
                maxLines: 4,
                validator: (v) => v!.isEmpty ? 'Data tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),

              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _imageUrlController,
                      label: 'Upload Gambar',
                      hint: 'masukkan link gambar',
                      prefixIcon: Icons.image_rounded,
                      validator: (v) =>
                          v!.isEmpty ? 'Gambar tidak boleh kosong' : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    height: 56,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF25C05).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.upload_file_rounded,
                        color: Color(0xFFF25C05),
                      ),
                      onPressed: () async {
                        final picker = ImagePicker();
                        final XFile? image = await picker.pickImage(
                          source: ImageSource.gallery,
                        );
                        if (image != null && mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Mengunggah gambar menu...'),
                            ),
                          );
                          try {
                            final bytes = await image.readAsBytes();
                            final url = await _campingService.uploadImage(
                              bytes,
                              image.name,
                            );
                            setState(() {
                              _imageUrlController.text = url;
                            });
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Gambar berhasil diunggah!'),
                                  backgroundColor: Color(0xFF2D6A4F),
                                ),
                              );
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Gagal: $e'),
                                  backgroundColor: const Color(0xFFE63946),
                                ),
                              );
                            }
                          }
                        }
                      },
                      tooltip: 'Upload Gambar',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Switch Tersedia
              _buildTersediaToggle(),
              const SizedBox(height: 32),

              // Tombol Simpan
              _buildSimpanButton(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    return StatefulBuilder(
      builder: (context, setState) {
        return AnimatedBuilder(
          animation: _imageUrlController,
          builder: (context, _) {
            final url = _imageUrlController.text;
            if (url.isEmpty) return const SizedBox();
            return ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 160,
                width: double.infinity,
                child: Image.network(
                  CampingService.getRenderUrl(url),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.white,
                    child: Icon(
                      Icons.broken_image_rounded,
                      color: Colors.grey.shade400,
                      size: 48,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildKategoriDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Kategori',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF2B2D42).withOpacity(0.8),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedKategori,
          dropdownColor: Colors.white,
          style: GoogleFonts.poppins(
            color: const Color(0xFF2B2D42),
            fontSize: 14,
          ),
          decoration: InputDecoration(
            prefixIcon: const Icon(
              Icons.category_rounded,
              color: Color(0xFFF25C05),
              size: 20,
            ),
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
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: Color(0xFFF25C05),
                width: 1.5,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 16,
              horizontal: 16,
            ),
          ),
          items: _kategoriList
              .map(
                (k) => DropdownMenuItem(
                  value: k,
                  child: Text(
                    k,
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF2B2D42),
                      fontSize: 14,
                    ),
                  ),
                ),
              )
              .toList(),
          onChanged: (val) => setState(() => _selectedKategori = val!),
        ),
      ],
    );
  }

  Widget _buildTersediaToggle() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Colors.white,
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline_rounded,
            color: Color(0xFFF25C05),
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Status Ketersediaan',
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF2B2D42),
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                Text(
                  _tersedia ? 'Menu Tersedia?' : 'Menu Tidak Tersedia?',
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF2B2D42).withOpacity(0.5),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: _tersedia,
            onChanged: (val) => setState(() => _tersedia = val),
            activeColor: const Color(0xFFF25C05),
            activeTrackColor: const Color(0xFFF25C05).withOpacity(0.3),
            inactiveTrackColor: Colors.grey.withOpacity(0.2),
            inactiveThumbColor: Colors.grey.withOpacity(0.4),
          ),
        ],
      ),
    );
  }

  Widget _buildSimpanButton() {
    return SizedBox(
      height: 56,
      child: ElevatedButton.icon(
        onPressed: _isLoading ? null : _simpan,
        icon: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Icon(
                _isEditing ? Icons.save_rounded : Icons.add_circle_rounded,
                color: Colors.white,
              ),
        label: Text(
          _isLoading
              ? 'Menyimpan...'
              : (_isEditing ? 'Simpan Perubahan' : 'Tambah Alat'),
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFF25C05),
          disabledBackgroundColor: const Color(0xFFF25C05).withOpacity(0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
      ),
    );
  }
}
