// lib/dashboard_screen.dart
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
      appBar: AppBar(title: Text("Dashboard Laporan")),
      body: reportAsync.when(
        data: (reports) {
          final total = reports.length;
          final done = reports.where((e) => e.status == 'done').length;

          return Column(
            children: [
              SummaryCard(total: total, done: done),

              Expanded(
                child: ListView.builder(
                  itemCount: reports.length,
                  itemBuilder: (context, i) {
                    final r = reports[i];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                        r.status == "done" ? Colors.green : Colors.red,
                        child: Icon(Icons.flag, color: Colors.white),
                      ),
                      title: Text(r.title),
                      subtitle: Text(r.description),
                      trailing: Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/detail',
                          arguments: r,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
        loading: () => Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("Error: $e")),
      ),
    );
  }
}
