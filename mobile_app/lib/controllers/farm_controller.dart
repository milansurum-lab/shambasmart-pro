import 'package:flutter/material.dart';
import '../models/farm_record.dart';
import '../services/farm_service.dart';

class FarmController extends ChangeNotifier {
  final FarmService _service = FarmService();

  List<FarmRecord> records = [];
  String selectedCategory = 'All';
  String subscriptionPlan = 'Free 14-Day Trial';
  bool isLoading = false;
  bool isSyncing = false;

  List<FarmRecord> get filteredRecords {
    if (selectedCategory == 'All') return records;
    return records.where((r) => r.category == selectedCategory).toList();
  }

  double get totalRevenue => records.fold<double>(0.0, (sum, r) => sum + r.revenueKes);
  double get totalExpense => records.fold<double>(0.0, (sum, r) => sum + r.expenseKes);
  double get netProfit => totalRevenue - totalExpense;
  int get unsyncedCount => records.where((r) => !r.synced).length;

  Future<void> loadRecords() async {
    isLoading = true;
    notifyListeners();
    records = await _service.getRecords();
    isLoading = false;
    notifyListeners();
  }

  void setCategory(String category) {
    selectedCategory = category;
    notifyListeners();
  }

  void activateProPlan() {
    subscriptionPlan = 'Pro Farmer (KES 300/mo)';
    notifyListeners();
  }

  Future<void> addRecord(FarmRecord record) async {
    await _service.addRecord(record);
    await loadRecords();
  }

  Future<void> syncRecords() async {
    isSyncing = true;
    notifyListeners();
    final unsynced = records.where((r) => !r.synced).toList();
    await _service.syncToCloud(unsynced);
    await loadRecords();
    isSyncing = false;
    notifyListeners();
  }
}
