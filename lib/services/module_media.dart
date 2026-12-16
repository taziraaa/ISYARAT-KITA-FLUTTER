import 'dart:convert';
import 'dart:typed_data';

const maxModuleImageBytes = 300000;
Uint8List? decodeModuleImage(dynamic value) {
  if (value is! String || value.length > 400000) return null;
  try {
    return base64Decode(value);
  } on FormatException {
    return null;
  }
}

List<Uint8List> decodeModuleImages(dynamic value) => value is List
    ? value.map(decodeModuleImage).whereType<Uint8List>().toList()
    : [];
String encodeModuleImage(Uint8List bytes) {
  if (bytes.length > maxModuleImageBytes || bytes.isEmpty) {
    throw const FormatException('Gambar maksimal 300 KB.');
  }
  return base64Encode(bytes);
}
