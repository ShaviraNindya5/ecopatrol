import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'db_helper.dart';
import 'summary_card.dart';

final reportStreamProvider =
StreamProvider<List<ReportModel>>((ref) {
  return FirestoreService().streamReports();
});

class DashboardScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportAsync = ref.watch(reportStreamProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          "EcoPatrol Dashboard",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      // 🌿 Background Lingkungan
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF2ECC71), // hijau lingkungan
              Color(0xFF27AE60),
              Color(0xFF1ABC9C), // air & selokan
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: reportAsync.when(
            data: (reports) {
              final total = reports.length;
              final done =
                  reports.where((e) => e.status == 'done').length;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),

                  // 📊 RINGKASAN LAPORAN
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SummaryCard(
                      total: total,
                      done: done,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 📋 DAFTAR LAPORAN
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.only(top: 24),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(32),
                        ),
                      ),
                      child: ListView.builder(
                        padding:
                        const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: reports.length,
                        itemBuilder: (context, i) {
                          final r = reports[i];
                          final isDone = r.status == "done";

                          return Container(
                            margin:
                            const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius:
                              BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black
                                      .withOpacity(0.08),
                                  blurRadius: 12,
                                  offset:
                                  const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: ListTile(
                              contentPadding:
                              const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(20),
                              ),

                              // 🌱 ICON STATUS LAPORAN
                              leading: CircleAvatar(
                                radius: 26,
                                backgroundColor: isDone
                                    ? Colors.green
                                    : Colors.red,
                                child: Icon(
                                  isDone
                                      ? Icons.eco
                                      : Icons.warning,
                                  color: Colors.white,
                                ),
                              ),

                              // 📝 JUDUL LAPORAN
                              title: Text(
                                r.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),

                              // 📍 DESKRIPSI
                              subtitle: Padding(
                                padding:
                                const EdgeInsets.only(top: 4),
                                child: Text(
                                  r.description,
                                  maxLines: 2,
                                  overflow:
                                  TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color:
                                    Colors.grey.shade700,
                                  ),
                                ),
                              ),

                              // ➜ DETAIL
                              trailing: Column(
                                mainAxisAlignment:
                                MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.chevron_right,
                                    color: Colors
                                        .grey.shade600,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    isDone
                                        ? "Selesai"
                                        : "Pending",
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isDone
                                          ? Colors.green
                                          : Colors.red,
                                      fontWeight:
                                      FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),

                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  '/detail',
                                  arguments: r,
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
            loading: () => const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
              ),
            ),
            error: (e, _) => Center(
              child: Text(
                "Terjadi kesalahan: $e",
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
