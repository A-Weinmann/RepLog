import 'dart:io';

/// Flutter's project generator can replace pubspec.lock with its template lock,
/// even with --no-pub. Keep both dependency files byte-for-byte, also on failure.
Future<int> preserveDependencyFiles(
  Directory project,
  Future<int> Function() create,
) async {
  final saved = <File, List<int>>{};
  for (final name in ['pubspec.yaml', 'pubspec.lock']) {
    final file = File.fromUri(project.uri.resolve(name));
    if (!await file.exists()) {
      throw StateError('Required dependency file is missing: ${file.path}');
    }
    saved[file] = await file.readAsBytes();
  }

  try {
    return await create();
  } finally {
    for (final entry in saved.entries) {
      await entry.key.writeAsBytes(entry.value, flush: true);
    }
  }
}

Future<void> main(List<String> args) async {
  const supported = {'android', 'windows', 'ios'};
  if (args.length != 1 ||
      args.single.split(',').any((platform) => !supported.contains(platform))) {
    stderr.writeln('Usage: dart tool/create_platforms.dart android[,windows,ios]');
    exitCode = 64;
    return;
  }
  final project = File.fromUri(Platform.script).parent.parent;
  try {
    exitCode = await preserveDependencyFiles(project, () async {
      final child = await Process.start(
        'flutter',
        [
          'create',
          '--platforms=${args.single}',
          '--project-name=replog',
          '--org=de.adrian',
          '--no-pub',
          '.',
        ],
        workingDirectory: project.path,
        runInShell: Platform.isWindows,
        mode: ProcessStartMode.inheritStdio,
      );
      return child.exitCode;
    });
  } catch (error) {
    stderr.writeln('Platform setup failed: $error');
    exitCode = 1;
  }
}
