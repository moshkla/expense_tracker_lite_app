import 'package:flutter/material.dart';

class Category {
  final String id;
  final String name;
  final String iconCodePoint;
  final String colorValue;
  final bool isDefault;

  Category({
    required this.id,
    required this.name,
    required this.iconCodePoint,
    required this.colorValue,
    this.isDefault = false,
  });

  IconData get icon {
    final codePoint = int.parse(iconCodePoint);
    return IconData(
      codePoint,
      fontFamily: 'MaterialIcons',
    );
  }

  // Helper method to get icon safely for release builds
  static IconData getIconData(String iconCodePoint) {
    final codePoint = int.parse(iconCodePoint);
    return IconData(
      codePoint,
      fontFamily: 'MaterialIcons',
    );
  }

  Color get color {
    return Color(int.parse(colorValue));
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'iconCodePoint': iconCodePoint,
      'colorValue': colorValue,
      'isDefault': isDefault,
    };
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as String,
      name: map['name'] as String,
      iconCodePoint: map['iconCodePoint'] as String,
      colorValue: map['colorValue'] as String,
      isDefault: map['isDefault'] as bool? ?? false,
    );
  }

  Category copyWith({
    String? id,
    String? name,
    String? iconCodePoint,
    String? colorValue,
    bool? isDefault,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      colorValue: colorValue ?? this.colorValue,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  // Default categories
  static List<Category> getDefaultCategories() {
    return [
      Category(
        id: 'groceries',
        name: 'Groceries',
        iconCodePoint: '${Icons.shopping_cart.codePoint}',
        colorValue: '0xFF5B7AFF',
        isDefault: true,
      ),
      Category(
        id: 'gas',
        name: 'Gas',
        iconCodePoint: '${Icons.local_gas_station.codePoint}',
        colorValue: '0xFF8B5CF6',
        isDefault: true,
      ),
      Category(
        id: 'entertainment',
        name: 'Entertainment',
        iconCodePoint: '${Icons.local_activity.codePoint}',
        colorValue: '0xFFFF6B9D',
        isDefault: true,
      ),
      Category(
        id: 'shopping',
        name: 'Shopping',
        iconCodePoint: '${Icons.shopping_bag.codePoint}',
        colorValue: '0xFFFFA726',
        isDefault: true,
      ),
      Category(
        id: 'newspaper',
        name: 'News Paper',
        iconCodePoint: '${Icons.newspaper.codePoint}',
        colorValue: '0xFFFFA726',
        isDefault: true,
      ),
      Category(
        id: 'transport',
        name: 'Transport',
        iconCodePoint: '${Icons.train.codePoint}',
        colorValue: '0xFF8B5CF6',
        isDefault: true,
      ),
      Category(
        id: 'rent',
        name: 'Rent',
        iconCodePoint: '${Icons.apartment.codePoint}',
        colorValue: '0xFF66BB6A',
        isDefault: true,
      ),
    ];
  }
}
