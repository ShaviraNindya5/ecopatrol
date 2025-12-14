import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'db_helper.dart';
import 'login_screen.dart';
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Izin kamera ditolak')),
      );
      return;
    }
    final picked =
    await ImagePicker().pickImage(source: source, imageQuality: 80);
    if (picked != null) {
      setState(() => _imageFile = File(picked.path));
    }
  }

  Future<void> _getLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // 1️ Cek GPS aktif atau tidak
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('GPS belum aktif')),
      );
      return;
    }

    // 2️ Cek permission lokasi
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Izin lokasi ditolak')),
      );
      return;
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Izin lokasi ditolak permanen. Aktifkan dari Settings.',
          ),
        ),
      );
      return;
    }

    // 3️ Ambil lokasi SEKETIKA
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() {
      _latitude = position.latitude;
      _longitude = position.longitude;
    });

    // 4️ Feedback ke user
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Lokasi didapatkan:\nLat: $_latitude, Long: $_longitude',
        ),
      ),
    );
  }



  Future<void> _submit() async {
    final email = ref.read(authProvider);
    if (email == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Anda harus login dulu')));
      return;
    }

    final title = _titleCtl.text.trim();
    final desc = _descCtl.text.trim();

    if (title.isEmpty ||
        desc.isEmpty ||
        _imageFile == null ||
        _latitude == null ||
        _longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Judul, deskripsi, foto, dan lokasi wajib diisi')));
      return;
    }

    setState(() => _isSubmitting = true);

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
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Laporan lingkungan berhasil dikirim')));
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal mengirim: $e')));
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userEmail = ref.watch(authProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          "Laporan Lingkungan",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF2ECC71),
              Color(0xFF27AE60),
              Color(0xFF1ABC9C),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // USER INFO
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFF2ECC71),
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                    title: Text(
                      userEmail ?? "-",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle:
                    const Text("Pelapor EcoPatrol (Warga)"),
                  ),

                  const SizedBox(height: 18),

                  // JUDUL
                  TextField(
                    controller: _titleCtl,
                    decoration: InputDecoration(
                      labelText: 'Judul Laporan',
                      hintText: 'Contoh: Tumpukan sampah di selokan',
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // DESKRIPSI
                  TextField(
                    controller: _descCtl,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: 'Deskripsi Lengkap',
                      hintText:
                      'Jelaskan kondisi, lokasi sekitar, dan dampaknya',
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // FOTO
                  _imageFile == null
                      ? GestureDetector(
                    onTap: _showImageSourceDialog,
                    child: Container(
                      height: 190,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                            color: Colors.grey.shade400),
                      ),
                      child: const Center(
                        child: Column(
                          mainAxisAlignment:
                          MainAxisAlignment.center,
                          children: [
                            Icon(Icons.camera_alt,
                                size: 36,
                                color: Colors.black54),
                            SizedBox(height: 8),
                            Text(
                              "Tambahkan Foto Bukti",
                              style: TextStyle(
                                  color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                      : Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.file(
                          _imageFile!,
                          height: 190,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _showImageSourceDialog,
                        icon: const Icon(Icons.edit),
                        label: const Text("Ganti Foto"),
                      )
                    ],
                  ),

                  const SizedBox(height: 16),

                  // LOKASI
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.location_on,
                            color: Colors.green),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _latitude == null
                                ? 'Lokasi belum ditandai'
                                : 'Lokasi berhasil ditandai',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                            Colors.green.shade700,
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(14)),
                          ),
                          onPressed: _getLocation,
                          child: const Text("Tag Lokasi"),
                        )
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // SUBMIT
                  _isSubmitting
                      ? const Center(
                      child: CircularProgressIndicator())
                      : SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                        const Color(0xFF0B6E4F),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(22),
                        ),
                      ),
                      onPressed: _submit,
                      child: const Text(
                        'Kirim Laporan Lingkungan',
                        style: TextStyle(
                            fontSize: 17,
                            color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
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
                title: const Text('Ambil dari Kamera'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Pilih dari Galeri'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
