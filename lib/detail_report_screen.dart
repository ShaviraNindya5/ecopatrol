// lib/detail_report_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'db_helper.dart';

class DetailReportScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ReportModel report =
    ModalRoute.of(context)!.settings.arguments as ReportModel;

    return Scaffold(
      appBar: AppBar(title: Text("Detail Laporan")),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Foto
            report.photoPath.isNotEmpty
                ? Image.file(File(report.photoPath),
                width: double.infinity, height: 250, fit: BoxFit.cover)
                : Container(
              width: double.infinity,
              height: 250,
              color: Colors.grey,
              child: Center(child: Text("Tidak ada foto")),
            ),

            ListTile(
              title: Text(report.title,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              subtitle: Text(report.description),
            ),

            ListTile(
              leading: Icon(Icons.location_on),
              title:
              Text("Lat: ${report.latitude}, Lng: ${report.longitude}"),
            ),

            ListTile(
              leading: Icon(Icons.person),
              title: Text("Pelapor: ${report.reporterEmail}"),
            ),

            Chip(
              label: Text(report.status.toUpperCase()),
              backgroundColor:
              report.status == 'done' ? Colors.green : Colors.red,
            ),
            SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  icon: Icon(Icons.edit),
                  label: Text("Edit / Tandai Selesai"),
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      '/edit',
                      arguments: report,
                    );
                  },
                ),
                ElevatedButton.icon(
                  icon: Icon(Icons.delete),
                  label: Text("Hapus"),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent),
                  onPressed: () async {
                    await FirestoreService().deleteReport(report.id!);
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
