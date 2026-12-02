import 'package:flutter/material.dart';
import '../controllers/farm_controller.dart';
import '../widgets/record_card.dart';
import 'add_record_screen.dart';
import 'record_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FarmController _controller = FarmController();

  @override
  void initState() {
    super.initState();
    _controller.loadRecords();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openSubscriptionDialog() {
    final phoneCtrl = TextEditingController(text: '0712345678');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0F172A),
        title: const Text('Upgrade to Pro Farmer SaaS'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Unlock unlimited livestock herds, vaccination alerts & PostgreSQL cloud backup for KES 300/month.',
              style: TextStyle(fontSize: 13, color: Colors.white70),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'M-PESA Phone Number', border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton.icon(
            onPressed: () {
              _controller.activateProPlan();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('M-PESA STK Push approved for ${phoneCtrl.text}! Pro Plan Active.'),
                  backgroundColor: const Color(0xFF059669),
                ),
              );
            },
            icon: const Icon(Icons.bolt),
            label: const Text('Pay KES 300 via M-PESA'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: const Color(0xFF0B1320),
            title: const Row(
              children: [
                Icon(Icons.agriculture, color: Color(0xFF10B981)),
                SizedBox(width: 8),
                Text('ShambaSmart Pro', style: TextStyle(fontWeight: FontWeight.w800)),
              ],
            ),
            actions: [
              TextButton.icon(
                onPressed: _controller.isSyncing
                    ? null
                    : () async {
                        await _controller.syncRecords();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Offline SQLite records synced with PostgreSQL Cloud!'),
                            backgroundColor: Color(0xFF059669),
                          ),
                        );
                      },
                icon: Icon(
                  Icons.cloud_sync,
                  color: _controller.unsyncedCount > 0 ? Colors.amber : const Color(0xFF10B981),
                ),
                label: Text(
                  _controller.unsyncedCount > 0 ? 'Sync (${_controller.unsyncedCount})' : 'Synced',
                  style: TextStyle(color: _controller.unsyncedCount > 0 ? Colors.amber : const Color(0xFF10B981)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: FilledButton.tonal(
                  onPressed: _openSubscriptionDialog,
                  child: Text(_controller.subscriptionPlan, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AddRecordScreen(controller: _controller)),
            ),
            backgroundColor: const Color(0xFF10B981),
            foregroundColor: Colors.black,
            icon: const Icon(Icons.add),
            label: const Text('Add Farm Record', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          body: _controller.isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Row(
                      children: [
                        _kpiCard('Gross Sales', 'KES ${_controller.totalRevenue.toStringAsFixed(0)}', const Color(0xFF10B981)),
                        const SizedBox(width: 10),
                        _kpiCard('Feed & Vet', 'KES ${_controller.totalExpense.toStringAsFixed(0)}', Colors.amber),
                        const SizedBox(width: 10),
                        _kpiCard('Net Profit', 'KES ${_controller.netProfit.toStringAsFixed(0)}', const Color(0xFF22D3EE)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ['All', 'Dairy', 'Goats & Sheep', 'Poultry'].map((tab) {
                          final active = _controller.selectedCategory == tab;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(tab),
                              selected: active,
                              selectedColor: const Color(0xFF10B981),
                              labelStyle: TextStyle(color: active ? Colors.black : Colors.white, fontWeight: FontWeight.bold),
                              onSelected: (_) => _controller.setCategory(tab),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    ..._controller.filteredRecords.map(
                      (r) => RecordCard(
                        record: r,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => RecordDetailsScreen(record: r)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 70),
                  ],
                ),
        );
      },
    );
  }

  Widget _kpiCard(String label, String value, Color accent) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: Colors.white60)),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: accent)),
          ],
        ),
      ),
    );
  }
}
