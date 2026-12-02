import 'package:flutter/material.dart';
import '../models/farm_record.dart';

class RecordCard extends StatelessWidget {
  final FarmRecord record;
  final VoidCallback? onTap;

  const RecordCard({
    super.key,
    required this.record,
    this.onTap,
  });

  IconData _iconForCategory(String category) {
    if (category == 'Dairy') return Icons.water_drop;
    if (category == 'Poultry') return Icons.egg_alt;
    return Icons.pets;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF0F172A),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.18),
          child: Icon(_iconForCategory(record.category), color: const Color(0xFF10B981)),
        ),
        title: Text(record.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '${record.category} • Output: ${record.metricValue} ${record.unit}',
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Text(
                  '+KES ${record.revenueKes.toStringAsFixed(0)}',
                  style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold, fontSize: 12),
                ),
                const SizedBox(width: 12),
                Text(
                  '-KES ${record.expenseKes.toStringAsFixed(0)}',
                  style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12),
                ),
                const Spacer(),
                Icon(
                  record.synced ? Icons.cloud_done : Icons.offline_pin,
                  size: 16,
                  color: record.synced ? const Color(0xFF22D3EE) : Colors.amber,
                ),
                const SizedBox(width: 4),
                Text(
                  record.synced ? 'PostgreSQL' : 'SQLite Local',
                  style: const TextStyle(fontSize: 11, color: Colors.white60),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
