import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

Future<bool> requestNativeMicPermission() async {
  if (Platform.isAndroid || Platform.isIOS) {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }
  return true;
}

Future<String> buildRecordingPath(String ext) async {
  final dir = await getTemporaryDirectory();
  return '${dir.path}/fluento_rec_${DateTime.now().millisecondsSinceEpoch}.$ext';
}

Future<Uint8List> readRecordedBytes(String path) async {
  return File(path).readAsBytes();
}
