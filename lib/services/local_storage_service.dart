import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/health_entry.dart';

class LocalStorageService {
  static const String _entriesKey = 'vitalo_entries_v1';

  final SharedPreferencesAsync _preferences =
      SharedPreferencesAsync();

  // Membaca seluruh catatan dari penyimpanan lokal.
  Future<List<HealthEntry>> loadEntries() async {
    final raw = await _preferences.getString(_entriesKey);

    if (raw == null) {
      return [];
    }

    final decoded = jsonDecode(raw) as List<dynamic>;

    return decoded.map((item) {
      return HealthEntry.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).toList();
  }

  // Menyimpan seluruh catatan ke penyimpanan lokal.
  Future<void> saveEntries(
    List<HealthEntry> entries,
  ) async {
    final encoded = jsonEncode(
      entries.map((entry) => entry.toJson()).toList(),
    );

    await _preferences.setString(
      _entriesKey,
      encoded,
    );
  }
}