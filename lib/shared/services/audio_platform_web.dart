import 'dart:typed_data';

import 'package:dio/dio.dart';

Future<bool> requestNativeMicPermission() async => true;

Future<String> buildRecordingPath(String ext) async => '';

Future<Uint8List> readRecordedBytes(String path) async {
  final resp = await Dio().get<List<int>>(
    path,
    options: Options(responseType: ResponseType.bytes),
  );
  return Uint8List.fromList(resp.data ?? const []);
}
