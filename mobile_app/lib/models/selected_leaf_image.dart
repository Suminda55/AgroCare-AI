import 'dart:typed_data';

class SelectedLeafImage {
  static const maxBytes = 10 * 1024 * 1024;

  final Uint8List bytes;
  final String filename;
  final String contentType;

  const SelectedLeafImage._({
    required this.bytes,
    required this.filename,
    required this.contentType,
  });

  factory SelectedLeafImage.fromBytes(Uint8List bytes) {
    if (bytes.isEmpty) {
      throw const FormatException('Image is empty.');
    }

    if (bytes.length > maxBytes) {
      throw const FormatException('Image exceeds 10 MB limit.');
    }

    final jpeg =
        bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF;

    const pngHeader = [137, 80, 78, 71, 13, 10, 26, 10];

    final png =
        bytes.length >= 8 &&
        List.generate(
          8,
          (i) => bytes[i] == pngHeader[i],
        ).every((matches) => matches);

    if (!jpeg && !png) {
      throw const FormatException('Select a JPEG or PNG image.');
    }

    return SelectedLeafImage._(
      bytes: bytes,
      filename: jpeg ? 'leaf.jpg' : 'leaf.png',
      contentType: jpeg ? 'image/jpeg' : 'image/png',
    );
  }
}
