// lib/add_report_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'db_helper.dart';
import 'login_screen.dart'; // untuk dapatkan email dari provider
import 'package:permission_handler/permission_handler.dart';

class AddReportScreen extends ConsumerStatefulWidget {
  AddReportScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AddReportScreen> createState() => _AddReportScreenState();
}

class _AddReportScreenState extends ConsumerState<AddReportScreen> {
  final _titleCtl = TextEditingController();
  final _descCtl = TextEditingController();
  File? _imageFile;
  double? _latitude;
  double? _longitude;
  bool _isSubmitting = false;

  final FirestoreService _firestoreService = FirestoreService();

  Future<void> _pickImage(ImageSource source) async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Izin kamera ditolak')));
      return;
    }
    final picked = await ImagePicker().pickImage(source: source, imageQuality: 80);
    if (picked != null) {
      setState(() => _imageFile = File(picked.path));
    }
  }

  Future<void> _getLocation() async {
    final status = await Permission.location.request();
    if (!status.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Izin lokasi ditolak')));
      return;
    }
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enable GPS di perangkat')));
      return;
    }
    Position pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    setState(() {
      _latitude = pos.latitude;
      _longitude = pos.longitude;
    });
  }

  Future<void> _submit() async {
    final email = ref.read(authProvider); // dari mahasiswa1
    if (email == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Anda harus login dulu')));
      return;
    }
    final title = _titleCtl.text.trim();
    final desc = _descCtl.text.trim();
    if (title.isEmpty || desc.isEmpty || _imageFile == null || _latitude == null || _longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Semua field wajib diisi (termasuk foto & lokasi)')));
      return;
    }
    setState(() => _isSubmitting = true);

    // NOTE: untuk kesederhanaan kita menyimpan path lokal image (image.path) ke Firestore.
    // Di production sebaiknya upload image ke storage (Firebase Storage) dan simpan URL.
    final report = ReportModel(
      title: title,
      description: desc,
      reporterEmail: email,
      photoPath: _imageFile!.path,
      latitude: _latitude!,
      longitude: _longitude!,
    );

    try {
      await _firestoreService.addReport(report);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Laporan berhasil dikirim')));
      Navigator.pop(context, true); // kembali ke home / dashboard
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal kirim: $e')));
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userEmail = ref.watch(authProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Laporan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.person),
              title: Text(userEmail ?? 'Unknown'),
              subtitle: const Text('Anda akan mengirim laporan ini'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _titleCtl,
              decoration: const InputDecoration(labelText: 'Judul Laporan'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descCtl,
              decoration: const InputDecoration(labelText: 'Deskripsi'),
              maxLines: 4,
            ),
            const SizedBox(height: 12),

            // foto
            _imageFile == null
                ? Container(
              width: double.infinity,
              height: 180,
              decoration: BoxDecoration(border: Border.all(color: Colors.grey)),
              child: Center(
                child: TextButton.icon(
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Ambil Foto / Pilih dari Galeri'),
                  onPressed: () => _showImageSourceDialog(),
                ),
              ),
            )
                : Column(
              children: [
                Image.file(_imageFile!, width: double.infinity, height: 180, fit: BoxFit.cover),
                TextButton.icon(
                  icon: const Icon(Icons.edit),
                  label: const Text('Ganti Foto'),
                  onPressed: () => _showImageSourceDialog(),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // lokasi
            Row(
              children: [
                Expanded(
                  child: Text(_latitude == null ? 'Lokasi belum ditag' : 'Lat: ${_latitude!.toStringAsFixed(6)}'),
                ),
                Expanded(
                  child: Text(_longitude == null ? '' : 'Lng: ${_longitude!.toStringAsFixed(6)}'),
                ),
                ElevatedButton(
                  onPressed: _getLocation,
                  child: const Text('Tag Lokasi Terkini'),
                ),
              ],
            ),

            const SizedBox(height: 20),

            _isSubmitting
                ? const CircularProgressIndicator()
                : SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submit,
                child: const Text('Kirim Laporan'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
        context: context,
        builder: (c) {
          return SafeArea(
            child: Wrap(
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text('Kamera'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: const Text('Galeri'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  },
                ),
              ],
            ),
          );
        });
  }
}
