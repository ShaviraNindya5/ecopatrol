// lib/edit_report_screen.dart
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
      appBar: AppBar(title: Text("Update Laporan")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _workDescCtl,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: "Deskripsi pekerjaan (opsional)",
              ),
            ),
            SizedBox(height: 20),

            newPhoto == null
                ? Text("Gunakan foto lama atau ganti foto")
                : Image.file(newPhoto!, width: double.infinity, height: 200),

            TextButton.icon(
              icon: Icon(Icons.photo),
              label: Text("Ganti Foto"),
              onPressed: () async {
                final picked = await ImagePicker().pickImage(
                    source: ImageSource.gallery, imageQuality: 80);
                if (picked != null) {
                  setState(() {
                    newPhoto = File(picked.path);
                  });
                }
              },
            ),

            SizedBox(height: 30),

            ElevatedButton.icon(
              icon: Icon(Icons.check),
              label: Text("Tandai Selesai"),
              onPressed: () async {
                await FirestoreService().updateReport(report.id!, {
                  'status': 'done',
                  'description': _workDescCtl.text.isEmpty
                      ? report.description
                      : _workDescCtl.text,
                  'photoPath': newPhoto?.path ?? report.photoPath,
                });

                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
