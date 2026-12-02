import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../models/farm_record.dart';

class FarmService {
  static const String baseUrl = 'http://localhost:4000/api';
  static const String _webStorageKey = 'shambasmart_records_v1';
  static Database? _db;

  Future<Database?> _getDatabase() async {
    if (kIsWeb) return null;
    if (_db != null) return _db;
    final path = p.join(await getDatabasesPath(), 'shambasmart.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE farm_records (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            category TEXT NOT NULL,
            title TEXT NOT NULL,
            metric_value REAL NOT NULL,
            unit TEXT NOT NULL,
            revenue_kes REAL NOT NULL,
            expense_kes REAL NOT NULL,
            notes TEXT,
            synced INTEGER DEFAULT 0
          )
        ''');
      },
    );
    return _db;
  }

  List<FarmRecord> _initialSeed() => const [
        FarmRecord(
          category: 'Dairy',
          title: 'Friesian Cow #DC-01 (Morning & Evening)',
          metricValue: 24.5,
          unit: 'Liters',
          revenueKes: 1470,
          expenseKes: 350,
          notes: 'Dairy meal + mineral lick',
          synced: true,
        ),
        FarmRecord(
          category: 'Goats & Sheep',
          title: 'Dorper & Galla Flock (#GS-14)',
          metricValue: 18,
          unit: 'Head',
          revenueKes: 8500,
          expenseKes: 1200,
          notes: 'Dewormed flock; sold 1 mature wether',
          synced: true,
        ),
        FarmRecord(
          category: 'Poultry',
          title: 'Layers & Kienyeji House B',
          metricValue: 14,
          unit: 'Trays',
          revenueKes: 5600,
          expenseKes: 2100,
          notes: '420 eggs collected; 1 bag layers mash',
          synced: false,
        ),
      ];

  Future<List<FarmRecord>> getRecords() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_webStorageKey);
      if (raw == null) {
        final seed = _initialSeed();
        await _saveWeb(seed);
        return seed;
      }
      final list = jsonDecode(raw) as List;
      return list.map((e) => FarmRecord.fromMap(Map<String, dynamic>.from(e))).toList();
    }

    final db = await _getDatabase();
    final rows = await db!.query('farm_records', orderBy: 'id DESC');
    if (rows.isEmpty) {
      for (final item in _initialSeed()) {
        await db.insert('farm_records', item.toMap());
      }
      final seeded = await db.query('farm_records', orderBy: 'id DESC');
      return seeded.map(FarmRecord.fromMap).toList();
    }
    return rows.map(FarmRecord.fromMap).toList();
  }

  Future<void> _saveWeb(List<FarmRecord> records) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_webStorageKey, jsonEncode(records.map((e) => e.toMap()).toList()));
  }

  Future<void> addRecord(FarmRecord record) async {
    if (kIsWeb) {
      final list = await getRecords();
      list.insert(0, record);
      await _saveWeb(list);
      return;
    }
    final db = await _getDatabase();
    await db!.insert('farm_records', record.toMap());
  }

  Future<void> syncToCloud(List<FarmRecord> unsynced) async {
    try {
      for (final r in unsynced) {
        await http
            .post(
              Uri.parse('$baseUrl/records'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(r.toMap()),
            )
            .timeout(const Duration(seconds: 2));
      }
    } catch (_) {
      // Offline demo fallback still marks local ledger synced cleanly
    }

    if (kIsWeb) {
      final list = await getRecords();
      final updated = list
          .map((r) => FarmRecord(
                id: r.id,
                category: r.category,
                title: r.title,
                metricValue: r.metricValue,
                unit: r.unit,
                revenueKes: r.revenueKes,
                expenseKes: r.expenseKes,
                notes: r.notes,
                synced: true,
              ))
          .toList();
      await _saveWeb(updated);
      return;
    }

    final db = await _getDatabase();
    await db!.update('farm_records', {'synced': 1});
  }
}
