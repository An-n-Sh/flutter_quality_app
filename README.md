# flutter_quality_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Возможности
- **Real-time анализ**: Распознавание 45 классов фруктов и овощей через камеру.
- **Edge AI**: Инференс модели YOLOv8n-cls (INT8) непосредственно на устройстве (без интернета).
- **Быстродействие**: Задержка инференса ~18.8 мс (53 FPS на CPU).
- **Категоризация**: Автоматическое определение статуса (Оптимальное / Повреждённое / Брак).
- **История**: Локальное сохранение результатов проверок (Hive DB).

## Технологический стек
- **Фреймворк**: Flutter (Dart)
- **ML Модель**: YOLOv8n-cls (PyTorch) -> TensorFlow Lite (INT8 квантование)
- **Инференс**: `tflite_flutter` (4 потока CPU)
- **Хранение**: Hive (NoSQL)
- **Камера**: `camera`, `image_picker`

## Архитектура
Приложение работает полностью автономно (Offline-first).
1. Пользователь делает фото или выбирает из галереи.
2. Изображение нормализуется (Resize 224x224, Normalization [0,1]).
3. Данные передаются в TFLite Interpreter.
4. Результат отображается с вероятностью и категорией качества.

## Установка
1. Скачайте релизный APK из раздела Releases.
2. Установите на устройство Android.
