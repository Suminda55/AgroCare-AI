import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:agrocare_ai/models/selected_leaf_image.dart';

void main() {
  test('JPEG header recognition', () {
    final image = SelectedLeafImage.fromBytes(
      Uint8List.fromList([255, 216, 255, 224]),
    );

    expect(image.filename, 'leaf.jpg');
    expect(image.contentType, 'image/jpeg');
  });

  test('PNG header recognition', () {
    final image = SelectedLeafImage.fromBytes(
      Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10]),
    );

    expect(image.filename, 'leaf.png');
    expect(image.contentType, 'image/png');
  });

  test('Empty image rejected', () {
    expect(
      () => SelectedLeafImage.fromBytes(Uint8List(0)),
      throwsFormatException,
    );
  });

  test('Unsupported image header rejected', () {
    expect(
      () => SelectedLeafImage.fromBytes(Uint8List.fromList([1, 2, 3, 4])),
      throwsFormatException,
    );
  });

  test('Oversized image rejected', () {
    expect(
      () => SelectedLeafImage.fromBytes(
        Uint8List(SelectedLeafImage.maxBytes + 1),
      ),
      throwsFormatException,
    );
  });
}
