enum HealthEntryType {
  water,
  sleep,
  activity,
}

class HealthEntry {
  final HealthEntryType type;
  final int amount;
  final DateTime date;
  final String? detail;

  const HealthEntry({
    required this.type,
    required this.amount,
    required this.date,
    this.detail,
  });

  // Mengubah object menjadi Map untuk penyimpanan.
  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'amount': amount,
      'date': date.toIso8601String(),
      'detail': detail,
    };
  }

  // Mengubah data penyimpanan kembali menjadi object.
  factory HealthEntry.fromJson(Map<String, dynamic> json) {
    return HealthEntry(
      type: HealthEntryType.values.byName(
        json['type'] as String,
      ),
      amount: json['amount'] as int,
      date: DateTime.parse(json['date'] as String),
      detail: json['detail'] as String?,
    );
  }
}