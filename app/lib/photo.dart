import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// E zvogëlon foton dhe e vë mbi të bardhë, si kartelat. Fotoja vizatohet nga e
/// para, prandaj vendndodhja dhe të dhënat e tjera të telefonit nuk publikohen.
Future<Uint8List?> cleanPhoto(Uint8List bytes) => compute(cleanPhotoSync, bytes);

Uint8List? cleanPhotoSync(Uint8List bytes) {
  final raw = img.decodeImage(bytes);
  if (raw == null) return null;
  var pic = img.bakeOrientation(raw);
  const most = 1200;
  if (pic.width > most || pic.height > most) {
    pic = pic.width >= pic.height ? img.copyResize(pic, width: most) : img.copyResize(pic, height: most);
  }
  final page = img.Image(width: pic.width, height: pic.height);
  img.fill(page, color: img.ColorRgb8(255, 255, 255));
  img.compositeImage(page, pic);
  return img.encodeJpg(page, quality: 84);
}
