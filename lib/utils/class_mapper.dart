/// Маппинг классов для YOLOv8n-cls (45 классов плодоовощной продукции)
library;

class ClassMapper {
  static const int classCount = 45;

  /// 🔥 Сырые названия классов (как в модели) — порядок ВАЖЕН!
  static const List<String> rawLabels = [
    // Apple (0-2)
    'apple_damaged', 'apple_fresh', 'apple_rotten',
    // Banana (3-5)
    'banana_damaged', 'banana_fresh', 'banana_overripe',
    // Bell Pepper (6-8)
    'bell_pepper_damaged', 'bell_pepper_fresh', 'bell_pepper_wilted',
    // Broccoli (9-11)
    'broccoli_fresh', 'broccoli_rotten', 'broccoli_yellowing',
    // Cabbage (12-14)
    'cabbage_fresh', 'cabbage_rotten', 'cabbage_wilted',
    // Carrot (15-17)
    'carrot_damaged', 'carrot_fresh', 'carrot_wilted',
    // Cucumber (18-20)
    'cucumber_damaged', 'cucumber_fresh', 'cucumber_old',
    // Eggplant (21-23)
    'eggplant_damaged', 'eggplant_fresh', 'eggplant_old',
    // Lemon (24-26)
    'lemon_fresh', 'lemon_moldy', 'lemon_old',
    // Mushroom (27-29)
    'mushroom_fresh', 'mushroom_old', 'mushroom_spoiled',
    // Onion (30-32)
    'onion_fresh', 'onion_rotten', 'onion_sprouted',
    // Orange (33-35)
    'orange_damaged', 'orange_fresh', 'orange_rotten',
    // Pear (36-38)
    'pear_damaged', 'pear_fresh', 'pear_overripe',
    // Potato (39-41)
    'potato_damaged', 'potato_fresh', 'potato_sprouted',
    // Tomato (42-44)
    'tomato_damaged', 'tomato_fresh', 'tomato_rotten',
  ];

  /// Человекочитаемые названия на русском
  static const Map<String, String> displayNames = {
    // Apple
    'apple_damaged': 'Яблоко: повреждённое',
    'apple_fresh': 'Яблоко: свежее',
    'apple_rotten': 'Яблоко: гнилое',
    // Banana
    'banana_damaged': 'Банан: повреждённый',
    'banana_fresh': 'Банан: свежий',
    'banana_overripe': 'Банан: перезрелый',
    // Bell Pepper
    'bell_pepper_damaged': 'Перец: повреждённый',
    'bell_pepper_fresh': 'Перец: свежий',
    'bell_pepper_wilted': 'Перец: увядший',
    // Broccoli
    'broccoli_fresh': 'Брокколи: свежая',
    'broccoli_rotten': 'Брокколи: гнилая',
    'broccoli_yellowing': 'Брокколи: пожелтевшая',
    // Cabbage
    'cabbage_fresh': 'Капуста: свежая',
    'cabbage_rotten': 'Капуста: гнилая',
    'cabbage_wilted': 'Капуста: увядшая',
    // Carrot
    'carrot_damaged': 'Морковь: повреждённая',
    'carrot_fresh': 'Морковь: свежая',
    'carrot_wilted': 'Морковь: увядшая',
    // Cucumber
    'cucumber_damaged': 'Огурец: повреждённый',
    'cucumber_fresh': 'Огурец: свежий',
    'cucumber_old': 'Огурец: старый',
    // Eggplant
    'eggplant_damaged': 'Баклажан: повреждённый',
    'eggplant_fresh': 'Баклажан: свежий',
    'eggplant_old': 'Баклажан: старый',
    // Lemon
    'lemon_fresh': 'Лимон: свежий',
    'lemon_moldy': 'Лимон: заплесневелый',
    'lemon_old': 'Лимон: старый',
    // Mushroom
    'mushroom_fresh': 'Грибы: свежие',
    'mushroom_old': 'Грибы: старые',
    'mushroom_spoiled': 'Грибы: испорченные',
    // Onion
    'onion_fresh': 'Лук: свежий',
    'onion_rotten': 'Лук: гнилой',
    'onion_sprouted': 'Лук: проросший',
    // Orange
    'orange_damaged': 'Апельсин: повреждённый',
    'orange_fresh': 'Апельсин: свежий',
    'orange_rotten': 'Апельсин: гнилой',
    // Pear
    'pear_damaged': 'Груша: повреждённая',
    'pear_fresh': 'Груша: свежая',
    'pear_overripe': 'Груша: перезрелая',
    // Potato
    'potato_damaged': 'Картофель: повреждённый',
    'potato_fresh': 'Картофель: свежий',
    'potato_sprouted': 'Картофель: проросший',
    // Tomato
    'tomato_damaged': 'Помидор: повреждённый',
    'tomato_fresh': 'Помидор: свежий',
    'tomato_rotten': 'Помидор: гнилой',
  };

  /// Категория качества на основе суффикса
  static String getCategory(String rawLabel) {
    if (rawLabel.endsWith('_fresh')) return '✅ Оптимальное';
    if (rawLabel.endsWith('_damaged')) return '⚠️ Повреждённое';
    if (rawLabel.endsWith('_rotten') || 
        rawLabel.endsWith('_moldy') || 
        rawLabel.endsWith('_spoiled')) {
      return '❌ Брак';
    }
    
    if (rawLabel.endsWith('_overripe') || 
        rawLabel.endsWith('_old') || 
        rawLabel.endsWith('_wilted') || 
        rawLabel.endsWith('_yellowing') ||
        rawLabel.endsWith('_sprouted')) {
      return '⏳ Низкое качество';
    }
    return '❓ Неизвестно';
  }

  /// Цвет категории для UI
  static String getCategoryColor(String category) {
    switch (category) {
      case '✅ Оптимальное': return '0xFF4CAF50'; // green
      case '⚠️ Повреждённое': return '0xFFFF9800'; // orange
      case '❌ Брак': return '0xFFF44336'; // red
      case '⏳ Низкое качество': return '0xFF9E9E9E'; // grey
      default: return '0xFF757575';
    }
  }

  // === Публичные методы ===

  static String getDisplayName(int index) {
    if (index < 0 || index >= classCount) return 'Неизвестно';
    final raw = rawLabels[index];
    return displayNames[raw] ?? raw.replaceAll('_', ' ').toUpperCase();
  }

  static String getRawLabel(int index) {
    if (index < 0 || index >= classCount) return 'unknown';
    return rawLabels[index];
  }

  static String getCategoryByIndex(int index) {
    return getCategory(getRawLabel(index));
  }

  static String getColorByIndex(int index) {
    return getCategoryColor(getCategoryByIndex(index));
  }

  /// Извлекает название продукта (apple, banana, etc.)
  static String getProduct(String rawLabel) {
    return rawLabel.split('_').first;
  }

  /// Извлекает состояние (fresh, damaged, etc.)
  static String getCondition(String rawLabel) {
    final parts = rawLabel.split('_');
    return parts.length > 1 ? parts.sublist(1).join('_') : 'unknown';
  }
}