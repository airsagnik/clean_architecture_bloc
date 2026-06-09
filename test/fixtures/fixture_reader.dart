import 'dart:io';
import 'package:path/path.dart' as p;

String fixture(String name) {
  String dir = p.dirname(Platform.script.toFilePath());
  String filePath = p.join(dir,'test/fixtures/$name');
  return File(filePath).readAsStringSync();
}
