import 'dart:typed_data';

class RecordedAudio {
  final Uint8List bytes;
  final String filename;

  const RecordedAudio({required this.bytes, required this.filename});
}
