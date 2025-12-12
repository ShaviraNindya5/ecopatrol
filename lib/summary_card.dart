// lib/summary_card.dart
import 'package:flutter/material.dart';

class SummaryCard extends StatelessWidget {
  final int total;
  final int done;

  const SummaryCard({required this.total, required this.done});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.green.shade50,
      margin: EdgeInsets.all(12),
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Total: $total",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text("Selesai: $done",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
