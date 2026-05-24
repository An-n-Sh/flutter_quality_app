// lib/services/custom_image_processor.dart
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:flutter/foundation.dart';

class CustomImageProcessor {
  final int inputSize;
  final bool isQuantized;

  const CustomImageProcessor({
    this.inputSize = 224, // 🔥 Должно совпадать с обучением!
    this.isQuantized = true, // true для best_int8.tflite
  });

  /// Возвращает динамический тип:
  /// - List<List<List<List<double>>>> для float32 [0.0, 1.0]
  /// - List<List<List<List<int>>>> для uint8 [0, 255] (если модель ждёт сырые байты)
  Future<dynamic> process(Uint8List bytes) async {
    final image = img.decodeImage(bytes);
    if (image == null) throw Exception('Не удалось декодировать изображение');

    // 1. Простой ресайз (как cv2.resize с INTER_LINEAR)
    final resized = img.copyResize(image, width: inputSize, height: inputSize);

    // 2. Для INT8-моделей Ultralytics: подаём float32 [0.0, 1.0]
    //    Квантование уже встроено в модель!
    return _encodeFloat32(resized);
  }

  /// Кодирование в float32 [0.0, 1.0] — как в Python: img_resized.astype(np.float32) / 255.0
  List<List<List<List<double>>>> _encodeFloat32(img.Image image) {
    return [
      List.generate(image.height, (y) {
        return List.generate(image.width, (x) {
          final pixel = image.getPixel(x, y);
          // 🔥 Извлечение каналов из 32-битного ARGB (image v4 API)
          final r = ((pixel >> 16) & 0xFF) / 255.0;
          final g = ((pixel >> 8) & 0xFF) / 255.0;
          final b = (pixel & 0xFF) / 255.0;
          // Порядок: RGB (как в Python: cv2.cvtColor BGR→RGB)
          return [r, g, b];
        });
      })
    ];
  }
}