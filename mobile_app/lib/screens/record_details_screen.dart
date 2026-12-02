import 'package:flutter/material.dart';
import '../models/farm_record.dart';

class RecordDetailsScreen extends StatelessWidget {
  final FarmRecord record;
  const RecordDetailsScreen({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    final profit = record.revenueKes - record.expenseKes;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enterprise Record Details'),
        backgroundColor: const Color(0xFF0B1320),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: const Color(0xFF0F172A),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(record.category.toUpperCase(),
                        style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 6),
                    Text(record.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const Divider(height: 28),
                    _row('Production Output', '${record.metricValue} ${record.unit}'),
                    _row('Gross Sales', 'KES ${record.revenueKes.toStringAsFixed(2)}'),
                    _row('Feed & Vet Expenses', 'KES ${record.expenseKes.toStringAsFixed(2)}'),
                    _row('Net Margin', 'KES ${profit.toStringAsFixed(2)}'),
                    _row('Sync Status', record.synced ? 'Synced to PostgreSQL Cloud' : 'Stored Locally in SQLite'),
                    if (record.notes.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      const Text('Field Notes:', style: TextStyle(color: Colors.white60, fontSize: 12)),
                      const SizedBox(height: 4),
                      Text(record.notes, style: const TextStyle(fontSize: 14)),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
