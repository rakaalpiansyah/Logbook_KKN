import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:logbook/core/constants.dart';
import 'package:logbook/data/models/logbook_entry.dart';
import 'package:logbook/data/models/user_profile.dart';
import 'package:logbook/data/repositories/logbook_repository.dart';
import 'package:logbook/main.dart';
import 'package:logbook/presentation/widgets/empty_state.dart';
import 'package:logbook/services/logbook_service.dart';

void main() {
  late Directory storage;
  final service = LogbookService(LogbookRepository());

  setUpAll(() async {
    storage = await Directory.systemTemp.createTemp('logbook_test_');
    Hive.init(storage.path);
    Hive.registerAdapter(UserProfileAdapter());
    Hive.registerAdapter(LogbookEntryAdapter());
    await Hive.openBox<UserProfile>(AppConstants.profileBox);
    await Hive.openBox<LogbookEntry>(AppConstants.logbookBox);
  });

  tearDownAll(() async {
    await Hive.close();
    await storage.delete(recursive: true);
  });

  setUp(() async {
    await Hive.box<LogbookEntry>(AppConstants.logbookBox).clear();
  });

  testWidgets('A new logbook opens on the empty dashboard', (tester) async {
    await tester.pumpWidget(const LogbookApp());
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(EmptyState), findsOneWidget);
  });

  test('Blank activities are rejected before saving', () async {
    await expectLater(
      service.addEntry(tanggal: DateTime(2026), kegiatan: '  ', output: 'Data'),
      throwsA(isA<LogbookException>()),
    );
    expect(service.getAllEntries(), isEmpty);
  });

  test(
    'Deleting an earlier entry preserves numbering and stored values',
    () async {
      for (final label in ['Survei', 'Diskusi', 'Evaluasi']) {
        await service.addEntry(
          tanggal: DateTime(2026),
          kegiatan: ' $label ',
          output: ' Catatan ',
        );
        if (label == 'Diskusi') {
          await service.deleteEntry(service.getAllEntries().first.id);
        }
      }
      await Hive.box<LogbookEntry>(AppConstants.logbookBox).close();
      await Hive.openBox<LogbookEntry>(AppConstants.logbookBox);
      final entries = service.getAllEntries();
      expect(entries.map((e) => e.nomor), [2, 3]);
      expect(entries.map((e) => e.kegiatan), ['Diskusi', 'Evaluasi']);
      expect(entries.last.output, 'Catatan');
    },
  );
}
