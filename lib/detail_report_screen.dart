import 'dart:io';
import 'package:flutter/material.dart';
import 'db_helper.dart';

class DetailReportScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ReportModel report =
    ModalRoute.of(context)!.settings.arguments as ReportModel;

    final isDone = report.status == 'done';

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          "Detail Laporan Lingkungan",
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // FOTO LAPORAN
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      )
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: report.photoPath.isNotEmpty
                        ? Image.file(
                      File(report.photoPath),
                      width: double.infinity,
                      height: 240,
                      fit: BoxFit.cover,
                    )
                        : Container(
                      width: double.infinity,
                      height: 240,
                      color: Colors.grey.shade300,
                      alignment: Alignment.center,
                      child: const Text("Tidak ada foto"),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // CARD DETAIL
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // JUDUL
                      Text(
                        report.title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      // DESKRIPSI
                      Text(
                        report.description,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade800,
                        ),
                      ),

                      const SizedBox(height: 18),
                      const Divider(),

                      // LOKASI
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.location_on,
                            color: Colors.green),
                        title: const Text(
                          "Lokasi Kejadian",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          "Lat: ${report.latitude}\nLng: ${report.longitude}",
                        ),
                      ),

                      // PELAPOR
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.person,
                            color: Colors.green),
                        title: const Text(
                          "Pelapor",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(report.reporterEmail),
                      ),

                      const SizedBox(height: 16),

                      // STATUS
                      Center(
                        child: Chip(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          label: Text(
                            isDone
                                ? "TELAH DITANGANI"
                                : "MENUNGGU TINDAKAN",
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                          backgroundColor:
                          isDone ? Colors.green : Colors.orange,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // TOMBOL AKSI
                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.edit),
                              label:
                              const Text("Edit / Tandai Selesai"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                const Color(0xFF0B6E4F),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(18),
                                ),
                              ),
                              onPressed: () {
                                Navigator.pushNamed(
                                  context,
                                  '/edit',
                                  arguments: report,
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.delete),
                              label: const Text("Hapus"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(18),
                                ),
                              ),
                              onPressed: () async {
                                final confirm = await showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title:
                                    const Text("Hapus Laporan?"),
                                    content: const Text(
                                        "Laporan ini akan dihapus permanen. Lanjutkan?"),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, false),
                                        child: const Text("Batal"),
                                      ),
                                      ElevatedButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, true),
                                        child: const Text("Hapus"),
                                      ),
                                    ],
                                  ),
                                );

                                if (confirm == true) {
                                  await FirestoreService()
                                      .deleteReport(report.id!);
                                  Navigator.pop(context);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
