// lib/screens/result_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import '../services/tflite_service.dart';

class ResultScreen extends StatelessWidget {
  final PredictionResult result;
  final String? imagePath;

  const ResultScreen({super.key, required this.result, this.imagePath});

  @override
  Widget build(BuildContext context) {
    final color = Color(int.parse(result.colorHex));
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Результат анализа'),
        backgroundColor: color.withOpacity(0.1),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Изображение
            if (imagePath != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(
                  File(imagePath!),
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    height: 220,
                    color: Colors.grey[300],
                    child: const Icon(Icons.broken_image, size: 60),
                  ),
                ),
              ),
            const SizedBox(height: 20),

            // Карточка результата
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: color, width: 2),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Категория качества (большой бейдж)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: color, width: 2),
                      ),
                      child: Text(
                        result.category,
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Название продукта
                    Text(
                      result.displayName,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),

                    // Детали
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Chip(
                          label: Text(result.product.toUpperCase()),
                          backgroundColor: Colors.grey[200],
                          labelStyle: const TextStyle(fontSize: 12),
                        ),
                        const SizedBox(width: 8),
                        Chip(
                          label: Text(result.condition.toUpperCase()),
                          backgroundColor: Colors.grey[200],
                          labelStyle: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Индикатор уверенности
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Уверенность модели'),
                            Text('${(result.top1Confidence * 100).toStringAsFixed(1)}%'),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: result.top1Confidence,
                            minHeight: 14,
                            backgroundColor: Colors.grey[300],
                            color: color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Top-5 предсказаний
                    if (result.top5.length > 1) ...[
                      const Divider(),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text('Топ-5 вариантов:', 
                            style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                      const SizedBox(height: 8),
                      ...result.top5.map((pred) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            Text(
                              '${pred.index + 1}. ',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                pred.displayName,
                                style: TextStyle(
                                  color: pred.index == result.top5.first.index
                                      ? color
                                      : Colors.black87,
                                  fontWeight: pred.index == result.top5.first.index
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                            Text(
                              '${(pred.confidence * 100).toStringAsFixed(1)}%',
                              style: TextStyle(
                                color: pred.index == result.top5.first.index
                                    ? color
                                    : Colors.grey[600],
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      )),
                    ],

                    const SizedBox(height: 12),
                    Text(
                      '⏱ Инференс: ${result.latencyMs} мс',
                      style: TextStyle(color: Colors.grey[500], fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Кнопки действий
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Назад'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[200],
                    foregroundColor: Colors.black87,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    // TODO: сохранить в историю с result.toJson()
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('✓ ${result.displayName} сохранён'),
                        backgroundColor: color,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  icon: const Icon(Icons.save),
                  label: const Text('Сохранить'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}