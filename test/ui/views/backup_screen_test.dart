import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:i18n_extension/i18n_extension.dart';
import 'package:yamemo2/services/memo/memo_service.dart';
import 'package:yamemo2/services/service_locator.dart';
import 'package:yamemo2/ui/views/backup_screen.dart';

class _FakeMemoService extends Fake implements MemoService {
  @override
  Future<Map<String, dynamic>> exportBackup() async => {
    'memos': ['大事なメモ'],
  };
}

/// share_plus のネイティブ側が返す生の値。
/// 空文字はキャンセル、activity 名は共有先の選択を表す。
const _rawDismissed = '';
const _rawSuccess = 'com.apple.DocumentManagerUICore.SaveToFiles';
const _rawUnavailable = 'dev.fluttercommunity.plus/share/unavailable';

void main() {
  const shareChannel = MethodChannel('dev.fluttercommunity.plus/share');
  const pathChannel = MethodChannel('plugins.flutter.io/path_provider');

  late Directory tempDir;
  late List<String> sharedContents;

  setUp(() async {
    await serviceLocator.reset();
    serviceLocator.registerSingleton<MemoService>(_FakeMemoService());
    tempDir = Directory.systemTemp.createTempSync('yamemo_backup_test');
    sharedContents = [];
  });

  tearDown(() {
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  /// 共有シートの結果を [share] に差し替えて、バックアップを作成する。
  Future<void> exportWith(
    WidgetTester tester,
    Future<String?> Function() share, {
    Locale locale = const Locale('en', 'US'),
  }) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(pathChannel, (_) async => tempDir.path);
    messenger.setMockMethodCallHandler(shareChannel, (call) async {
      expect(call.method, 'shareFilesWithResult');
      final path = ((call.arguments as Map)['paths'] as List).single as String;
      sharedContents.add(File(path).readAsStringSync());
      return share();
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(pathChannel, null);
      messenger.setMockMethodCallHandler(shareChannel, null);
    });

    await tester.pumpWidget(
      I18n(
        initialLocale: locale,
        child: const MaterialApp(home: BackupScreen()),
      ),
    );
    await tester.pump();

    // 一時ファイルの読み書きは実際の I/O なので、fake async の外で待つ。
    await tester.runAsync(() async {
      await tester.tap(find.byIcon(Icons.backup_outlined));
      for (var i = 0; i < 100; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        await tester.pump();
        if (find.byType(CircularProgressIndicator).evaluate().isEmpty) return;
      }
      fail('バックアップ処理が終わらない');
    });
    await tester.pump();
  }

  void expectSharedAndCleanedUp() {
    expect(sharedContents, hasLength(1));
    expect(jsonDecode(sharedContents.single), {
      'memos': ['大事なメモ'],
    });
    expect(tempDir.listSync(), isEmpty);
  }

  const completed = 'Backup completed.';
  const cancelled = 'Backup cancelled. It was not saved.';
  const unknown =
      'Could not confirm whether the backup was saved. Please check the destination.';

  testWidgets('共有できたら完了と表示する', (tester) async {
    await exportWith(tester, () async => _rawSuccess);

    expect(find.text(completed), findsOneWidget);
    expectSharedAndCleanedUp();
  });

  testWidgets('キャンセルしたら保存されていないと表示する', (tester) async {
    await exportWith(tester, () async => _rawDismissed);

    expect(find.text(cancelled), findsOneWidget);
    expect(find.text(completed), findsNothing);
    expectSharedAndCleanedUp();
  });

  for (final raw in [_rawUnavailable, null]) {
    testWidgets('結果が分からなければ完了と言い切らない (raw: $raw)', (tester) async {
      await exportWith(tester, () async => raw);

      expect(find.text(unknown), findsOneWidget);
      expect(find.text(completed), findsNothing);
      expectSharedAndCleanedUp();
    });
  }

  testWidgets('共有が例外で失敗しても一時ファイルを残さない', (tester) async {
    await exportWith(
      tester,
      () async => throw PlatformException(code: 'error', message: 'boom'),
    );

    expect(find.textContaining('Unexpected Error.'), findsOneWidget);
    expect(find.text(completed), findsNothing);
    expectSharedAndCleanedUp();
  });

  for (final (raw, message) in [
    (_rawSuccess, 'バックアップが完了しました。'),
    (_rawDismissed, 'バックアップをキャンセルしました。保存されていません。'),
    (_rawUnavailable, 'バックアップが保存されたか確認できませんでした。保存先を確認してください。'),
  ]) {
    testWidgets('日本語で表示する: $message', (tester) async {
      await exportWith(
        tester,
        () async => raw,
        locale: const Locale('ja', 'JP'),
      );

      expect(find.text(message), findsOneWidget);
    });
  }
}
