class FarmRecord {
  final int? id;
  final String category; // Dairy, Goats & Sheep, Poultry
  final String title;
  final double metricValue;
  final String unit;
  final double revenueKes;
  final double expenseKes;
  final String notes;
  final bool synced;

  const FarmRecord({
    this.id,
    required this.category,
    required this.title,
    required this.metricValue,
    required this.unit,
    required this.revenueKes,
    required this.expenseKes,
    this.notes = '',
    this.synced = false,
  });

  factory FarmRecord.fromMap(Map<String, dynamic> map) {
    return FarmRecord(
      id: map['id'] == null ? null : int.tryParse(map['id'].toString()),
      category: map['category']?.toString() ?? 'Dairy',
      title: map['title']?.toString() ?? '',
      metricValue: double.tryParse(map['metric_value']?.toString() ?? '0') ?? 0.0,
      unit: map['unit']?.toString() ?? 'Units',
      revenueKes: double.tryParse(map['revenue_kes']?.toString() ?? '0') ?? 0.0,
      expenseKes: double.tryParse(map['expense_kes']?.toString() ?? '0') ?? 0.0,
      notes: map['notes']?.toString() ?? '',
      synced: map['synced'] == 1 || map['synced'] == true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'category': category,
      'title': title,
      'metric_value': metricValue,
      'unit': unit,
      'revenue_kes': revenueKes,
      'expense_kes': expenseKes,
      'notes': notes,
      'synced': synced ? 1 : 0,
    };
  }
}
