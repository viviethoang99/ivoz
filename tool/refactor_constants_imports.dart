import 'dart:io';

/// Refactors imports to use the constants barrel file.
/// - Replaces any import that targets files under `constants/`
///   except `constants.dart` with `package:ivoz/constants/constants.dart`.
Future<void> main() async {
  final root = Directory('lib');
  final files = await _listDartFiles(root);
  int changed = 0;

  for (final file in files) {
    final content = await file.readAsString();
    final lines = content.split('\n');
    bool fileChanged = false;

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (line.trim().startsWith('import')) {
        final hasConstants = line.contains('/constants/');
        final isBarrel = line.contains("constants/constants.dart");
        if (hasConstants && !isBarrel) {
          lines[i] = "import 'package:ivoz/constants/constants.dart';";
          fileChanged = true;
        }
      }
    }

    if (fileChanged) {
      await file.writeAsString(lines.join('\n'));
      changed++;
      stdout.writeln('Updated: ${file.path}');
    }
  }
  stdout.writeln('Refactor complete. Files changed: $changed');
}

Future<List<File>> _listDartFiles(Directory dir) async {
  final dartFiles = <File>[];
  await for (final entity in dir.list(recursive: true, followLinks: false)) {
    if (entity is File && entity.path.endsWith('.dart')) {
      dartFiles.add(entity);
    }
  }
  return dartFiles;
}
