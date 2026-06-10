import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../helpers/database_helper.dart';
import '../../models/guest.dart';

class GuestFormScreen extends StatefulWidget {
  final Guest? guest;
  const GuestFormScreen({super.key, this.guest});

  @override
  State<GuestFormScreen> createState() => _GuestFormScreenState();
}

class _GuestFormScreenState extends State<GuestFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  String? _idCardPhotoPath; // menyimpan path foto KTP
  final ImagePicker _picker = ImagePicker();

  bool get _isEditing => widget.guest != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _nameController.text = widget.guest!.name;
      _phoneController.text = widget.guest!.phone;
      _addressController.text = widget.guest!.address ?? '';
      _idCardPhotoPath = widget.guest!.idCardPhoto;
    }
  }

  // Fungsi pilih foto dari kamera atau galeri
  Future<void> _pickImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(
      source: source,
      imageQuality: 80, // kompres kualitas biar tidak terlalu besar
    );
    if (image != null) {
      setState(() {
        _idCardPhotoPath = image.path;
      });
    }
  }

  // Tampilkan pilihan: Kamera atau Galeri
  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Pilih Foto KTP',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFE8EAF6),
                child: Icon(Icons.camera_alt, color: Color(0xFF3949AB)),
              ),
              title: const Text('Ambil dari Kamera'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFE0F2F1),
                child: Icon(Icons.photo_library, color: Color(0xFF00897B)),
              ),
              title: const Text('Pilih dari Galeri'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _saveGuest() async {
    if (!_formKey.currentState!.validate()) return;

    if (_idCardPhotoPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto KTP wajib diupload!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final guest = Guest(
      id: widget.guest?.id,
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      idCardPhoto: _idCardPhotoPath,
      address: _addressController.text.trim(),
    );

    final db = await DatabaseHelper.instance.database;

    if (_isEditing) {
      await db.update('guests', guest.toMap(),
          where: 'id = ?', whereArgs: [guest.id]);
    } else {
      await db.insert('guests', guest.toMap());
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Tamu' : 'Tambah Tamu'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Nama
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              // No. Telepon
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'No. Telepon',
                  prefixIcon: Icon(Icons.phone),
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'No. telepon wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              // Upload Foto KTP
              const Text(
                'Foto KTP',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 8),

              // Tampilan area upload foto
              GestureDetector(
                onTap: _showImageSourceDialog,
                child: Container(
                  width: double.infinity,
                  height: _idCardPhotoPath != null ? 200 : 130,
                  decoration: BoxDecoration(
                    color: Colors.teal.withOpacity(0.05),
                    border: Border.all(
                      color: _idCardPhotoPath != null
                          ? Colors.teal
                          : Colors.grey.shade400,
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _idCardPhotoPath != null
                      // Tampilkan foto jika sudah dipilih
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Stack(
                            children: [
                              Image.file(
                                File(_idCardPhotoPath!),
                                width: double.infinity,
                                height: 200,
                                fit: BoxFit.cover,
                              ),
                              // Tombol ganti foto
                              Positioned(
                                bottom: 8,
                                right: 8,
                                child: ElevatedButton.icon(
                                  onPressed: _showImageSourceDialog,
                                  icon: const Icon(Icons.edit, size: 14),
                                  label: const Text('Ganti',
                                      style: TextStyle(fontSize: 12)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.teal,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 6),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      // Tampilkan placeholder jika belum ada foto
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo,
                                size: 40,
                                color: Colors.teal.withOpacity(0.5)),
                            const SizedBox(height: 8),
                            const Text(
                              'Upload Foto KTP',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.teal,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Kamera atau Galeri',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 16),

              // Alamat
              TextFormField(
                controller: _addressController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Alamat (opsional)',
                  prefixIcon: Icon(Icons.location_on),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),

              // Tombol Simpan
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _saveGuest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text(
                    _isEditing ? 'Simpan Perubahan' : 'Tambah Tamu',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}