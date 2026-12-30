import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../tool/create_platforms.dart';

void main() {
  late Directory project;
  late File manifest;
  late File lock;
  final manifestBytes = 'name: replog\r\n'.codeUnits;
  final lockBytes = '# original lock\r\n'.codeUnits;

  setUp(() async {
    project = await Directory.systemTemp.createTemp('replog-platform-test-');
    manifest = File.fromUri(project.uri.resolve('pubspec.yaml'));
    lock = File.fromUri(project.uri.resolve('pubspec.lock'));
    await manifest.writeAsBytes(manifestBytes);
    await lock.writeAsBytes(lockBytes);
  });

  tearDown(() async {
    await project.delete(recursive: true);
  });

  test('platform creation restores the original dependency files', () async {
    final result = await preserveDependencyFiles(project, () async {
      await manifest.writeAsString('template manifest');
      await lock.writeAsString('template lock');
      return 0;
    });
    expect(result, 0);
    expect(await manifest.readAsBytes(), manifestBytes);
    expect(await lock.readAsBytes(), lockBytes);
  });

  test('nonzero exit and exceptions still restore dependency files', () async {
    final result = await preserveDependencyFiles(project, () async {
      await lock.delete();
      return 65;
    });
    expect(result, 65);
    expect(await lock.readAsBytes(), lockBytes);
    await expectLater(
      preserveDependencyFiles(project, () async {
        await manifest.writeAsString('modified');
        throw StateError('generator failed');
      }),
      throwsStateError,
    );
    expect(await manifest.readAsBytes(), manifestBytes);
    expect(await lock.readAsBytes(), lockBytes);
  });

  test('missing lockfile stops before platform generation', () async {
    await lock.delete();
    var called = false;
    await expectLater(
      preserveDependencyFiles(project, () async {
        called = true;
        return 0;
      }),
      throwsStateError,
    );
    expect(called, isFalse);
    expect(await manifest.readAsBytes(), manifestBytes);
  });
}
