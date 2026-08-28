// ignore_for_file: avoid_print
import 'dart:io';

void main() {
  final dir = Directory('lib');
  if (!dir.existsSync()) return;

  final files = dir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));

  for (final file in files) {
    String content = file.readAsStringSync();
    if (content.contains('.withOpacity(')) {
      content = content.replaceAll('.withOpacity(', '.withValues(alpha: ');
      file.writeAsStringSync(content);
      print('Fixed \${file.path}');
    }
  }
}
