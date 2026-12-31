import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:eres_ai/core/services/memory_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MemoryRepository', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('loads an empty timeline when no data exists', () async {
      final repository = MemoryRepository();
      expect(await repository.load(), isEmpty);
    });

    test('adds entries and returns newest first', () async {
      final repository = MemoryRepository();
      final older = MemoryEntry(
        id: 'older',
        title: 'Old note',
        note: '',
        createdAt: DateTime(2025, 1, 1),
      );
      final newer = MemoryEntry(
        id: 'newer',
        title: 'New note',
        note: 'Details',
        createdAt: DateTime(2025, 2, 1),
      );

      await repository.add(older);
      await repository.add(newer);

      final entries = await repository.load();
      expect(entries.map((entry) => entry.id), ['newer', 'older']);
      expect(entries.first.note, 'Details');
    });

    test('deletes only the requested entry', () async {
      final repository = MemoryRepository();
      await repository.add(MemoryEntry(
        id: 'one',
        title: 'One',
        note: '',
        createdAt: DateTime(2025, 1, 1),
      ));
      await repository.add(MemoryEntry(
        id: 'two',
        title: 'Two',
        note: '',
        createdAt: DateTime(2025, 1, 2),
      ));

      await repository.delete('one');

      final entries = await repository.load();
      expect(entries.map((entry) => entry.id), ['two']);
    });

    test('rejects duplicate IDs', () async {
      final repository = MemoryRepository();
      final entry = MemoryEntry(
        id: 'same',
        title: 'Note',
        note: '',
        createdAt: DateTime(2025, 1, 1),
      );

      await repository.add(entry);
      await expectLater(repository.add(entry), throwsStateError);
    });

    test('ignores malformed records without crashing', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        MemoryRepository.storageKey,
        '[{"id":"ok","title":"Valid","note":"","createdAt":"2025-01-01T00:00:00.000"},{"id":"bad"}]',
      );

      final entries = await MemoryRepository(preferences: prefs).load();
      expect(entries, hasLength(1));
      expect(entries.single.id, 'ok');
    });
  });
}
