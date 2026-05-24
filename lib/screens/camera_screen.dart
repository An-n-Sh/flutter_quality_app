// lib/screens/camera_screen.dart
import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../model/history_item.dart';
import '../services/history_service.dart';
import '../services/tflite_service.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller;
  final _tflite = TFLiteService();
  final _picker = ImagePicker();

  bool _isProcessing = false;
  bool _isInitialized = false;

  PredictionResult? _result;
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    _initCameraAndModel();
  }

  /// Инициализация камеры и загрузка модели
  Future<void> _initCameraAndModel() async {
    try {
      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        _showError('Камеры не найдены');
        return;
      }

      _controller = CameraController(
        cameras.first,
        ResolutionPreset.medium,
      );

      await _controller!.initialize();
      await _tflite.loadModel('assets/models/best_int8.tflite');

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      _showError('Инициализация: ${e.toString().split('\n').first}');
    }
  }

  /// 📷 Съёмка с камеры + анализ + сохранение в историю
  Future<void> _captureAndAnalyze() async {
    if (!_isInitialized ||
        _controller == null ||
        !_tflite.isLoaded ||
        _isProcessing) {
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final xfile = await _controller!
          .takePicture()
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () => throw TimeoutException('Таймаут камеры'),
          );

      final bytes = await xfile.readAsBytes();
      final res = await _tflite.runInference(bytes);

      // ✅ СОХРАНЕНИЕ В ИСТОРИЮ
      await HistoryService.add(
        HistoryItem(
          imagePath: xfile.path,
          displayName: res.displayName,
          category: res.category,
          confidence: res.top1Confidence,
          timestamp: DateTime.now(),
        ),
      );

      if (mounted) {
        setState(() {
          _result = res;
          _imagePath = xfile.path;
        });
      }
    } catch (e) {
      _showError('Съёмка: ${e.toString().split('\n').first}');
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  /// 📂 Выбор из галереи + анализ + сохранение в историю
  Future<void> _pickFromGallery() async {
    if (!_isInitialized || !_tflite.isLoaded || _isProcessing) {
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1024,
      );

      if (image == null) {
        return; // Пользователь отменил выбор
      }

      final bytes = await image.readAsBytes();
      final res = await _tflite.runInference(bytes);

      // ✅ СОХРАНЕНИЕ В ИСТОРИЮ
      await HistoryService.add(
        HistoryItem(
          imagePath: image.path,
          displayName: res.displayName,
          category: res.category,
          confidence: res.top1Confidence,
          timestamp: DateTime.now(),
        ),
      );

      if (mounted) {
        setState(() {
          _result = res;
          _imagePath = image.path;
        });
      }
    } catch (e) {
      _showError('Галерея: ${e.toString().split('\n').first}');
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  /// Показ сообщения об ошибке
  void _showError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.orange[800],
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Экран загрузки
    if (!_isInitialized || _controller == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('📸 Анализ качества')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Загрузка камеры и модели...'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('📸 Анализ качества')),
      body: Stack(
        children: [
          // Превью камеры
          CameraPreview(_controller!),

          // Карточка результата (поверх камеры)
          if (_result != null)
            Positioned(
              top: 20,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _result!.displayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Категория: ${_result!.category}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    Text(
                      'Уверенность: ${(_result!.top1Confidence * 100).toStringAsFixed(1)}%',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    Text(
                      '⏱ ${_result!.latencyMs} мс',
                      style: const TextStyle(color: Colors.greenAccent),
                    ),
                  ],
                ),
              ),
            ),

          // Кнопки управления (внизу)
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Кнопка галереи
                    FloatingActionButton(
                      heroTag: 'gallery',
                      backgroundColor: Colors.blueGrey,
                      onPressed: _isProcessing ? null : _pickFromGallery,
                      child: const Icon(Icons.photo_library, size: 28),
                    ),
                    const SizedBox(width: 40),
                    // Кнопка камеры
                    FloatingActionButton(
                      heroTag: 'camera',
                      backgroundColor: Colors.green,
                      onPressed: _isProcessing ? null : _captureAndAnalyze,
                      child: _isProcessing
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 3,
                              ),
                            )
                          : const Icon(Icons.camera_alt, size: 28),
                    ),
                  ],
                ),
                // Превью выбранного/снятого фото
                if (_imagePath != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(_imagePath!),
                        height: 150,
                        width: 150,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          height: 150,
                          width: 150,
                          color: Colors.grey[300],
                          child: const Icon(Icons.broken_image),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    _tflite.dispose();
    super.dispose();
  }
}