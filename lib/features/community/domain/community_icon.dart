import 'dart:typed_data';

class CommunityIcon {
  CommunityIcon(Uint8List content) : bytes = Uint8List.fromList(content) {
    if (bytes.isEmpty || bytes.length > maxBytes) {
      throw const FormatException('La imagen debe pesar como máximo 5 MiB.');
    }
    if (!isPng && !isJpeg) {
      throw const FormatException('Selecciona una imagen JPEG o PNG.');
    }
  }

  static const maxBytes = 5 * 1024 * 1024;
  final Uint8List bytes;

  bool get isPng =>
      bytes.length >= 8 &&
      bytes[0] == 137 &&
      bytes[1] == 80 &&
      bytes[2] == 78 &&
      bytes[3] == 71 &&
      bytes[4] == 13 &&
      bytes[5] == 10 &&
      bytes[6] == 26 &&
      bytes[7] == 10;

  bool get isJpeg =>
      bytes.length >= 3 &&
      bytes[0] == 255 &&
      bytes[1] == 216 &&
      bytes[2] == 255;

  String get subtype => isPng ? 'png' : 'jpeg';
  String get filename => isPng ? 'community.png' : 'community.jpg';
}
