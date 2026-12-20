import 'package:flutter_test/flutter_test.dart';

import 'package:vitalo/data/models/health_entry.dart';
import 'package:vitalo/providers/vitalo_provider.dart';
import 'package:vitalo/services/local_storage_service.dart';

// Penyimpanan sementara khusus unit testing.
class FakeStorage implements LocalStorageService {
  List<HealthEntry> _data = [];

  @override
  Future<List<HealthEntry>> loadEntries() async {
    return List<HealthEntry>.from(_data);
  }

  @override
  Future<void> saveEntries(
    List<HealthEntry> entries,
  ) async {
    _data = List<HealthEntry>.from(entries);
  }
}

void main() {
  final today = DateTime(2026, 12, 20);

  test('Data awal kosong', () async {
    final provider = VitaloProvider(FakeStorage());
    await provider.load();

    expect(provider.entries, isEmpty);
    expect(provider.isLoading, false);

    provider.dispose();
  });

  test('Air minum dapat dijumlahkan', () async {
    final provider = VitaloProvider(FakeStorage());
    await provider.load();

    await provider.addWater(2, date: today);
    await provider.addWater(1, date: today);

    expect(provider.waterGlassesFor(today), 3);

    provider.dispose();
  });

  test('Catatan tidur dapat diperbarui', () async {
    final provider = VitaloProvider(FakeStorage());
    await provider.load();

    await provider.saveSleep(
      360,
      'Cukup',
      date: today,
    );

    await provider.saveSleep(
      420,
      'Nyenyak',
      date: today,
    );

    expect(provider.sleepMinutesFor(today), 420);
    expect(provider.sleepQualityFor(today), 'Nyenyak');
    expect(provider.entriesFor(today).length, 1);

    provider.dispose();
  });

  test('Durasi aktivitas dapat dijumlahkan', () async {
    final provider = VitaloProvider(FakeStorage());
    await provider.load();

    await provider.addActivity(20, 'Jalan', date: today);
    await provider.addActivity(15, 'Lari', date: today);

    expect(provider.activityMinutesFor(today), 35);

    provider.dispose();
  });

  test('Catatan dikelompokkan berdasarkan tanggal', () async {
    final provider = VitaloProvider(FakeStorage());
    await provider.load();

    final yesterday = DateTime(2026, 12, 19);

    await provider.addWater(2, date: yesterday);
    await provider.addWater(3, date: today);

    expect(provider.waterGlassesFor(yesterday), 2);
    expect(provider.waterGlassesFor(today), 3);

    provider.dispose();
  });

  test('Data dapat dimuat ulang dari penyimpanan', () async {
    final storage = FakeStorage();

    final firstProvider = VitaloProvider(storage);
    await firstProvider.load();

    await firstProvider.addWater(5, date: today);
    firstProvider.dispose();

    final secondProvider = VitaloProvider(storage);
    await secondProvider.load();

    expect(secondProvider.waterGlassesFor(today), 5);

    secondProvider.dispose();
  });

  test('Model dapat dikonversi ke JSON dan kembali', () {
    final entry = HealthEntry(
      type: HealthEntryType.water,
      amount: 3,
      date: today,
    );

    final restored = HealthEntry.fromJson(
      entry.toJson(),
    );

    expect(restored.type, HealthEntryType.water);
    expect(restored.amount, 3);
    expect(restored.date, today);
  });
}