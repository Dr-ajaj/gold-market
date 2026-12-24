import 'dart:io';

import 'package:path_provider/path_provider.dart';

Future<File> _file() async =>
    File('${(await getApplicationSupportDirectory()).path}${Platform.pathSeparator}first_run.json');

/// اختيارات أول تشغيل، محفوظة على الجهاز فقط.
Future<String?> readPrefs() async {
  try {
    final f = await _file();
    return await f.exists() ? await f.readAsString() : null;
  } on Object {
    return null;
  }
}

Future<void> writePrefs(String json) async {
  try {
    final f = await _file();
    await f.parent.create(recursive: true);
    await f.writeAsString(json, flush: true);
  } on Object {
    // تعذّر الحفظ: تظهر شاشة البداية مرة أخرى فقط.
  }
}
