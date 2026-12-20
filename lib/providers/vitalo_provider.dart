import 'package:flutter/foundation.dart';

import '../data/models/health_entry.dart';
import '../services/local_storage_service.dart';

class VitaloProvider extends ChangeNotifier {
  final LocalStorageService _storage;

  VitaloProvider(this._storage);

  List<HealthEntry> _entries = [];

  bool _isLoading = true;
  bool _isSaving = false;
  String? _loadError;

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get loadError => _loadError;

  // Data hanya dapat dibaca dari luar Provider.
  List<HealthEntry> get entries =>
      List<HealthEntry>.unmodifiable(_entries);

  // Memuat data yang tersimpan.
  Future<void> load() async {
    if (_isSaving) return;

    _isLoading = true;
    _loadError = null;

    notifyListeners();

    try {
      _entries = await _storage.loadEntries();
    } catch (error) {
      _loadError = 'Gagal memuat catatan: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Membandingkan tanggal tanpa memperhatikan jam.
  bool _isSameDay(DateTime first, DateTime second) {
    final a = first.toLocal();
    final b = second.toLocal();

    return a.year == b.year &&
        a.month == b.month &&
        a.day == b.day;
  }

  // Mendapatkan catatan berdasarkan tanggal.
  List<HealthEntry> entriesFor(DateTime date) {
    return _entries
        .where((entry) => _isSameDay(entry.date, date))
        .toList();
  }

  // Menghitung jumlah catatan berdasarkan kategori.
  int _totalFor(
    HealthEntryType type,
    DateTime date,
  ) {
    return entriesFor(date)
        .where((entry) => entry.type == type)
        .fold<int>(
          0,
          (total, entry) => total + entry.amount,
        );
  }

  int waterGlassesFor(DateTime date) {
    return _totalFor(HealthEntryType.water, date);
  }

  int sleepMinutesFor(DateTime date) {
    return _totalFor(HealthEntryType.sleep, date);
  }

  int activityMinutesFor(DateTime date) {
    return _totalFor(HealthEntryType.activity, date);
  }

  // Ringkasan hari ini.
  int get waterGlasses =>
      waterGlassesFor(DateTime.now());

  int get sleepMinutes =>
      sleepMinutesFor(DateTime.now());

  int get activityMinutes =>
      activityMinutesFor(DateTime.now());

  // Mendapatkan kualitas tidur pada tanggal tertentu.
  String? sleepQualityFor(DateTime date) {
    for (final entry in entriesFor(date)) {
      if (entry.type == HealthEntryType.sleep) {
        return entry.detail;
      }
    }

    return null;
  }

  // Menambahkan catatan air minum.
  Future<void> addWater(
    int glasses, {
    DateTime? date,
  }) async {
    if (glasses <= 0) {
      throw ArgumentError('Jumlah gelas harus lebih dari 0.');
    }

    final entry = HealthEntry(
      type: HealthEntryType.water,
      amount: glasses,
      date: date ?? DateTime.now(),
    );

    await _commit([..._entries, entry]);
  }

  // Menyimpan durasi dan kualitas tidur.
  Future<void> saveSleep(
    int minutes,
    String quality, {
    DateTime? date,
  }) async {
    if (minutes <= 0 || quality.trim().isEmpty) {
      throw ArgumentError('Data tidur tidak valid.');
    }

    final selectedDate = date ?? DateTime.now();

    final updated = _entries.where((entry) {
      final sameDay = _isSameDay(
        entry.date,
        selectedDate,
      );

      return !(entry.type == HealthEntryType.sleep &&
          sameDay);
    }).toList();

    updated.add(
      HealthEntry(
        type: HealthEntryType.sleep,
        amount: minutes,
        date: selectedDate,
        detail: quality,
      ),
    );

    await _commit(updated);
  }

  // Menambahkan catatan aktivitas fisik.
  Future<void> addActivity(
    int minutes,
    String activityType, {
    DateTime? date,
  }) async {
    if (minutes <= 0 || activityType.trim().isEmpty) {
      throw ArgumentError('Data aktivitas tidak valid.');
    }

    final entry = HealthEntry(
      type: HealthEntryType.activity,
      amount: minutes,
      date: date ?? DateTime.now(),
      detail: activityType,
    );

    await _commit([..._entries, entry]);
  }

  // Menyimpan data sebelum memperbarui state.
  Future<void> _commit(
    List<HealthEntry> updatedEntries,
  ) async {
    if (_isLoading || _loadError != null || _isSaving) {
      throw StateError('Penyimpanan belum siap.');
    }

    _isSaving = true;
    notifyListeners();

    try {
      await _storage.saveEntries(updatedEntries);

      _entries = updatedEntries;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}