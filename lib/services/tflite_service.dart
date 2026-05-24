// lib/services/tflite_service.dart
import 'package:flutter/foundation.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'image_processor.dart'; // Убедитесь, что импорт верный
import '../utils/class_mapper.dart';

class TFLiteService {
  Interpreter? _interpreter;
  
  // 🔥 Процессор: inputSize должен совпадать с обучением (обычно 224 для YOLOv8-cls)
  // isQuantized=true, но мы подаем float32 [0,1], так как квантование встроено в модель
  late final CustomImageProcessor _processor = const CustomImageProcessor(
    inputSize: 224, 
    isQuantized: true,
  );

  bool get isLoaded => _interpreter != null;

  /// Загрузка модели из ассетов
  Future<void> loadModel(String path) async {
    try {
      debugPrint('🔄 Загрузка модели: $path');
      
      final opts = InterpreterOptions();
      opts.threads = 4; // Ваш бенчмарк: 4 потока для ~50 FPS
      
      _interpreter = await Interpreter.fromAsset(path, options: opts);
      
      // Проверка тензоров для отладки
      final inputTensor = _interpreter!.getInputTensor(0);
      final outputTensor = _interpreter!.getOutputTensor(0);
      
      debugPrint('✅ Модель загружена!');
      debugPrint('📥 Input: shape=${inputTensor.shape}, type=${inputTensor.type}');
      debugPrint('📤 Output: shape=${outputTensor.shape}, type=${outputTensor.type}');
      
    } catch (e, stack) {
      debugPrint('❌ Ошибка загрузки модели: $e');
      debugPrint('📋 Stack: $stack');
      rethrow;
    }
  }

  /// Запуск инференса
  Future<PredictionResult> runInference(Uint8List bytes) async {
    if (!isLoaded) {
      throw StateError('Model not loaded. Call loadModel() first.');
    }

    // 1. Предобработка изображения (возвращает List<double> [0.0, 1.0])
    final input = await _processor.process(bytes);

    // 2. Подготовка выходного буфера: [1, 45] для 45 классов
    // Используем List.generate для совместимости с Interpreter.run()
    final output = List.generate(
      1,
      (_) => List.filled(ClassMapper.classCount, 0.0),
    );

    // 3. Замер времени инференса (ИСПРАВЛЕНО: одна переменная sw)
    final sw = Stopwatch()..start();
    
    // Запуск инференса
    _interpreter!.run(input, output);
    
    final latency = sw.elapsedMilliseconds;
    sw.stop(); // 🔥 Останавливаем, чтобы убрать warning "unused variable"

    // 4. Парсинг результатов
    final probs = output[0]; // Берем первый (и единственный) батч
    
    // 🔍 Отладочный вывод первых вероятностей
    if (kDebugMode) {
      final top3 = List<int>.generate(probs.length, (i) => i)
        ..sort((a, b) => probs[b].compareTo(probs[a]));
      final top3Debug = top3.take(3).map((i) => '${ClassMapper.getRawLabel(i)}:${probs[i].toStringAsFixed(2)}').join(', ');
      debugPrint('📊 Top-3: $top3Debug | Max: ${probs[top3[0]].toStringAsFixed(3)} | Latency: ${latency}ms');
    }

    // Сортировка индексов по убыванию вероятности
    final sorted = List<int>.generate(probs.length, (i) => i)
      ..sort((a, b) => probs[b].compareTo(probs[a]));

    final top1Index = sorted[0];
    final top1Confidence = probs[top1Index];
    final rawLabel = ClassMapper.getRawLabel(top1Index);

    // Формирование Top-5 списка
    final top5 = sorted.take(5).map((i) {
      return TopPrediction(
        index: i,
        rawLabel: ClassMapper.getRawLabel(i),
        displayName: ClassMapper.getDisplayName(i),
        confidence: probs[i],
      );
    }).toList();

    return PredictionResult(
      rawLabel: rawLabel,
      displayName: ClassMapper.getDisplayName(top1Index),
      product: ClassMapper.getProduct(rawLabel),
      condition: ClassMapper.getCondition(rawLabel),
      category: ClassMapper.getCategoryByIndex(top1Index),
      colorHex: ClassMapper.getColorByIndex(top1Index),
      top1Confidence: top1Confidence,
      top5: top5,
      latencyMs: latency,
      timestamp: DateTime.now(),
    );
  }

  /// Освобождение ресурсов
  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    debugPrint('🔚 TFLiteService disposed');
  }
}

// =============================================================================
// 📦 Модели данных (можно вынести в отдельные файлы, но удобно держать тут)
// =============================================================================

class PredictionResult {
  final String rawLabel;          // apple_fresh
  final String displayName;       // Яблоко: свежее
  final String product;           // apple
  final String condition;         // fresh
  final String category;          // ✅ Оптимальное
  final String colorHex;          // 0xFF4CAF50
  final double top1Confidence;    // 0.924
  final List<TopPrediction> top5; // Топ-5 предсказаний
  final int latencyMs;            // 14
  final bool userCorrected;
  final DateTime timestamp;  // 2024-05-20 14:30:00
  

  PredictionResult({
    required this.rawLabel,
    required this.displayName,
    required this.product,
    required this.condition,
    required this.category,
    required this.colorHex,
    required this.top1Confidence,
    required this.top5,
    required this.latencyMs,
    required this.timestamp,
    this.userCorrected = false,
  });

  PredictionResult copyWith({
    String? rawLabel,
    String? displayName,
    String? product,
    String? condition,
    String? category,
    String? colorHex,
    double? top1Confidence,
    List<TopPrediction>? top5,
    int? latencyMs,
    DateTime? timestamp,
    bool? userCorrected,
  }) {
    return PredictionResult(
      rawLabel: rawLabel ?? this.rawLabel,
      displayName: displayName ?? this.displayName,
      product: product ?? this.product,
      condition: condition ?? this.condition,
      category: category ?? this.category,
      colorHex: colorHex ?? this.colorHex,
      top1Confidence: top1Confidence ?? this.top1Confidence,
      top5: top5 ?? this.top5,
      latencyMs: latencyMs ?? this.latencyMs,
      timestamp: timestamp ?? this.timestamp,
      userCorrected: userCorrected ?? this.userCorrected,
    );
  }

  Map<String, dynamic> toJson() => {
    'label': displayName,
    'raw_label': rawLabel,
    'product': product,
    'condition': condition,
    'category': category,
    'confidence': top1Confidence,
    'latency_ms': latencyMs,
    'timestamp': timestamp.toIso8601String(),
    'top5': top5.map((p) => p.toJson()).toList(),
  };
}

class TopPrediction {
  final int index;
  final String rawLabel;
  final String displayName;
  final double confidence;

  TopPrediction({
    required this.index,
    required this.rawLabel,
    required this.displayName,
    required this.confidence,
  });

  Map<String, dynamic> toJson() => {
    'index': index,
    'label': displayName,
    'raw_label': rawLabel,
    'confidence': confidence,
  };
}