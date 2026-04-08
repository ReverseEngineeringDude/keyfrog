
import 'dart:io';

void main() {
  final safeLimit = 9007199254740991;
  final dir = Directory('lib');
  final gFiles = dir.listSync(recursive: true).where((e) => e.path.endsWith('.g.dart'));

  var idCounter = 100;

  for (var file in gFiles) {
    if (file is File) {
      var content = file.readAsStringSync();
      var changed = false;

      // Regex matches any id: literal that is too large (decimal or hex)
      // Positive/negative decimal or hex literals.
      final idRegex = RegExp(r'id:\s+(-?(?:\d+|0x[0-9A-Fa-f]+)),');
      
      content = content.replaceAllMapped(idRegex, (m) {
        final rawValue = m.group(1)!;
        int? val;
        if (rawValue.startsWith('0x')) {
          val = int.tryParse(rawValue.substring(2), radix: 16);
          if (rawValue.startsWith('-0x')) { // Handle negative hex if present
             val = -int.parse(rawValue.substring(3), radix: 16);
          }
        } else {
          val = int.tryParse(rawValue);
        }

        if (val != null && val.abs() > safeLimit) {
          changed = true;
          final newId = idCounter++;
          print('Patching ID $rawValue -> $newId in ${file.path}');
          return 'id: $newId,';
        }
        return m.group(0)!;
      });

      if (changed) {
        file.writeAsStringSync(content);
      }
    }
  }
}
