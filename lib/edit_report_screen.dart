import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'db_helper.dart';

class EditReportScreen extends StatefulWidget {
  @override
  State<EditReportScreen> createState() => _EditReportScreenState();
}

class _EditReportScreenState extends State<EditReportScreen> {
  File? newPhoto;
  final _workDescCtl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final ReportModel report =
    ModalRoute.of(context)!.settings.arguments as ReportModel;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          "Tindak Lanjut Laporan",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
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
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // INFO LAPORAN
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFF2ECC71),
                      child: Icon(Icons.assignment, color: Colors.white),
                    ),
                    title: Text(
                      report.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold),
                    ),
                    subtitle:
                    const Text("Penanganan oleh petugas"),
                  ),

                  const SizedBox(height: 18),

                  // DESKRIPSI PEKERJAAN
                  TextField(
                    controller: _workDescCtl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: "Catatan / Deskripsi Pekerjaan",
                      hintText:
                      "Contoh: Sampah sudah dibersihkan dan diangkut",
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // FOTO LAPORAN
                  Text(
                    "Foto Bukti Penanganan",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  const SizedBox(height: 10),

                  Container(
                    width: double.infinity,
                    height: 220,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(18),
                      border:
                      Border.all(color: Colors.grey.shade400),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: newPhoto == null
                          ? Image.file(
                        File(report.photoPath),
                        fit: BoxFit.cover,
                      )
                          : Image.file(
                        newPhoto!,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // GANTI FOTO
                  Center(
                    child: TextButton.icon(
                      icon: const Icon(Icons.photo_camera,
                          color: Colors.green),
                      label: const Text(
                        "Ganti / Tambah Foto",
                        style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.green.shade50,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () async {
                        final picked =
                        await ImagePicker().pickImage(
                          source: ImageSource.gallery,
                          imageQuality: 80,
                        );

                        if (picked != null) {
                          setState(() {
                            newPhoto = File(picked.path);
                          });
                        }
                      },
                    ),
                  ),

                  const SizedBox(height: 28),

                  // TANDAI SELESAI
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.check_circle),
                      label: const Text("Tandai Laporan Selesai"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                        const Color(0xFF0B6E4F),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(22),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: () async {
                        final confirm = await showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text(
                                "Selesaikan Laporan?"),
                            content: const Text(
                                "Laporan akan ditandai selesai dan tidak bisa diubah lagi."),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(ctx, false),
                                child: const Text("Batal"),
                              ),
                              ElevatedButton(
                                onPressed: () =>
                                    Navigator.pop(ctx, true),
                                child:
                                const Text("Ya, Selesai"),
                              ),
                            ],
                          ),
                        );

                        if (confirm != true) return;

                        await FirestoreService()
                            .updateReport(report.id!, {
                          'status': 'done',
                          'description':
                          _workDescCtl.text.trim().isEmpty
                              ? report.description
                              : _workDescCtl.text.trim(),
                          'photoPath':
                          newPhoto?.path ?? report.photoPath,
                        });

                        Navigator.pop(context);
                      },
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
}
