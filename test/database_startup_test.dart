import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hambro/core/database/isar_service.dart';
import 'package:hambro/features/routines/data/routine_model.dart';
import 'package:hambro/features/workout_session/data/workout_session_model.dart';
import 'package:hambro/main.dart';
import 'package:isar/isar.dart';

void main() {
  testWidgets('shows recovery and retries after an opening failure', (
    tester,
  ) async {
    final attempt = Completer<IsarService>();
    var calls = 0;
    final error = DatabaseStartupException(
      DatabaseStartupStage.openDatabase,
      IsarError('Simulated failure'),
      directory: 'test-data',
    );
    await tester.pumpWidget(
      HambroStartup(
        openDatabase: () {
          calls++;
          if (calls == 1) return Future.error(error);
          return attempt.future;
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Yerel veritabanı açılamadı.'), findsOneWidget);
    expect(find.text('test-data'), findsOneWidget);
    await tester.tap(find.text('Tekrar Dene'));
    await tester.pump();
    expect(calls, 2);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Tekrar Dene'), findsNothing);

    attempt.completeError(error);
    await tester.pumpAndSettle();
    expect(find.text('Tekrar Dene'), findsOneWidget);
  });

  final isarLibrary = Platform.environment['HAMBRO_TEST_ISAR_DLL'];
  group(
    'Windows native database recovery',
    () {
      late Directory directory;

      File file(String name) =>
          File('${directory.path}${Platform.pathSeparator}$name');

      Future<IsarService> open() =>
          IsarService.init(customDirectory: directory.path);

      final openFailure = isA<DatabaseStartupException>().having(
        (error) => error.stage,
        'stage',
        DatabaseStartupStage.openDatabase,
      );

      setUpAll(() async {
        await Isar.initializeIsarCore(
          libraries: {Abi.windowsX64: isarLibrary!},
        );
      });

      setUp(() async {
        directory = await Directory.systemTemp.createTemp('hambro_recovery_');
      });

      tearDown(() async {
        await Isar.getInstance(IsarService.dbName)?.close();
        await directory.delete(recursive: true);
      });

      test(
        'keeps corrupt database and unrelated files across retries',
        () async {
          final corrupt = file('hambro_db.isar');
          final corruptBytes = List<int>.filled(1024 * 1024, 255);
          await corrupt.writeAsBytes(corruptBytes, flush: true);
          final unrelated = file('default.isar');
          final unrelatedLock = file('default.isar.lock');
          await unrelated.writeAsString('another database');
          await unrelatedLock.writeAsString('another database lock');

          for (var attempt = 0; attempt < 2; attempt++) {
            await expectLater(open(), throwsA(openFailure));
            expect(await corrupt.readAsBytes(), orderedEquals(corruptBytes));
            expect(await unrelated.readAsString(), 'another database');
            expect(await unrelatedLock.readAsString(), 'another database lock');
          }
        },
      );

      test('keeps an actual workout when Windows denies file access', () async {
        final service = await open();
        final workout = WorkoutSessionModel(title: 'Preserve this workout');
        final id = await service.isar.writeTxn(
          () => service.isar.workoutSessionModels.put(workout),
        );
        await service.isar.close();

        final database = file('hambro_db.isar');
        final originalBytes = await database.readAsBytes();
        final locker = await Process.start(
          'powershell.exe',
          [
            '-NoProfile',
            '-Command',
            r'''
$ErrorActionPreference = 'Stop'
$file = [IO.File]::Open($env:HAMBRO_LOCK_FILE, 'Open', 'Read', 'None')
try {
  [Console]::WriteLine('locked')
  [Console]::ReadLine() | Out-Null
} finally {
  $file.Dispose()
}
''',
          ],
          environment: {'HAMBRO_LOCK_FILE': database.path},
        );
        final stderr = locker.stderr.transform(utf8.decoder).join();
        try {
          final ready = await locker.stdout
              .transform(utf8.decoder)
              .transform(const LineSplitter())
              .first
              .timeout(
                const Duration(seconds: 10),
                onTimeout: () => throw StateError('File lock was not ready'),
              );
          expect(ready, 'locked');
          await expectLater(
            open().timeout(
              const Duration(seconds: 10),
              onTimeout: () => throw StateError('Isar open did not return'),
            ),
            throwsA(openFailure),
          );
        } finally {
          locker.kill();
          await locker.exitCode.timeout(const Duration(seconds: 10));
          await stderr;
        }

        expect(await database.readAsBytes(), orderedEquals(originalBytes));
        final reopened = await open();
        expect(
          (await reopened.isar.workoutSessionModels.get(id))?.title,
          workout.title,
        );
      });

      test(
        'does not re-seed default routines after user deletes the last routine',
        () async {
          // 1. İlk kurulumda varsayılan şablonlar oluşturulmalı
          final firstOpen = await open();
          final initialRoutines =
              await firstOpen.isar.routineModels.where().findAll();
          expect(initialRoutines, isNotEmpty);

          // 2. Kullanıcı tüm şablonları (sonuncusu dahil) bilerek siliyor
          await firstOpen.isar.writeTxn(() async {
            await firstOpen.isar.routineModels.clear();
          });
          expect(await firstOpen.isar.routineModels.count(), 0);
          await firstOpen.isar.close();

          // 3. Uygulama yeniden açıldığında varsayılan şablonlar geri gelmemeli
          final secondOpen = await open();
          expect(await secondOpen.isar.routineModels.count(), 0);
          expect(await file(IsarService.metaFileName).exists(), isTrue);
        },
      );
    },
    skip: !Platform.isWindows || isarLibrary == null
        ? 'Set HAMBRO_TEST_ISAR_DLL to the built Windows Isar library.'
        : false,
  );
}
