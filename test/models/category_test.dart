import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker_lite_app/models/category.dart';

void main() {
  group('Category Model', () {
    test('should create a Category with all fields', () {
      final category = Category(
        id: 'test-id',
        name: 'Test Category',
        iconCodePoint: '58701',
        colorValue: '0xFFFF5722',
        isDefault: false,
      );

      expect(category.id, 'test-id');
      expect(category.name, 'Test Category');
      expect(category.iconCodePoint, '58701');
      expect(category.colorValue, '0xFFFF5722');
      expect(category.isDefault, false);
    });

    test('should parse icon from iconCodePoint', () {
      final category = Category(
        id: 'test-id',
        name: 'Test Category',
        iconCodePoint: '58701',
        colorValue: '0xFFFF5722',
        isDefault: false,
      );

      expect(category.icon, isA<IconData>());
      expect(category.icon.codePoint, 58701);
    });

    test('should parse color from colorValue', () {
      final category = Category(
        id: 'test-id',
        name: 'Test Category',
        iconCodePoint: '58701',
        colorValue: '0xFFFF5722',
        isDefault: false,
      );

      expect(category.color, isA<Color>());
      expect(category.color.toARGB32(), 0xFFFF5722);
    });

    test('should convert Category to Map', () {
      final category = Category(
        id: 'test-id',
        name: 'Test Category',
        iconCodePoint: '58701',
        colorValue: '0xFFFF5722',
        isDefault: false,
      );

      final map = category.toMap();

      expect(map['id'], 'test-id');
      expect(map['name'], 'Test Category');
      expect(map['iconCodePoint'], '58701');
      expect(map['colorValue'], '0xFFFF5722');
      expect(map['isDefault'], false);
    });

    test('should create Category from Map', () {
      final map = {
        'id': 'test-id',
        'name': 'Test Category',
        'iconCodePoint': '58701',
        'colorValue': '0xFFFF5722',
        'isDefault': false,
      };

      final category = Category.fromMap(map);

      expect(category.id, 'test-id');
      expect(category.name, 'Test Category');
      expect(category.iconCodePoint, '58701');
      expect(category.colorValue, '0xFFFF5722');
      expect(category.isDefault, false);
    });

    test('should return 7 default categories', () {
      final defaults = Category.getDefaultCategories();

      expect(defaults.length, 7);
      expect(defaults.every((c) => c.isDefault), true);
    });

    test('default categories have correct names', () {
      final defaults = Category.getDefaultCategories();
      final names = defaults.map((c) => c.name).toList();

      expect(names.contains('Groceries'), true);
      expect(names.contains('Gas'), true);
      expect(names.contains('Entertainment'), true);
      expect(names.contains('Shopping'), true);
      expect(names.contains('News Paper'), true);
      expect(names.contains('Transport'), true);
      expect(names.contains('Rent'), true);
    });

    test('default categories have unique IDs', () {
      final defaults = Category.getDefaultCategories();
      final ids = defaults.map((c) => c.id).toSet();

      expect(ids.length, defaults.length);
    });

    test('default categories have valid icon code points', () {
      final defaults = Category.getDefaultCategories();

      for (final category in defaults) {
        final codePoint = int.parse(category.iconCodePoint);
        expect(codePoint, greaterThan(0));
        expect(category.icon, isA<IconData>());
      }
    });

    test('default categories have valid color values', () {
      final defaults = Category.getDefaultCategories();

      for (final category in defaults) {
        expect(category.colorValue.startsWith('0x'), true);
        expect(category.color, isA<Color>());
      }
    });

    test('should handle round-trip serialization', () {
      final original = Category(
        id: 'test-id',
        name: 'Test Category',
        iconCodePoint: '58701',
        colorValue: '0xFFFF5722',
        isDefault: false,
      );

      final map = original.toMap();
      final deserialized = Category.fromMap(map);

      expect(deserialized.id, original.id);
      expect(deserialized.name, original.name);
      expect(deserialized.iconCodePoint, original.iconCodePoint);
      expect(deserialized.colorValue, original.colorValue);
      expect(deserialized.isDefault, original.isDefault);
    });

    test('icon property consistently returns same IconData', () {
      final category = Category(
        id: 'test-id',
        name: 'Test Category',
        iconCodePoint: '58701',
        colorValue: '0xFFFF5722',
        isDefault: false,
      );

      final icon1 = category.icon;
      final icon2 = category.icon;

      expect(icon1.codePoint, icon2.codePoint);
      expect(icon1.fontFamily, icon2.fontFamily);
    });

    test('color property consistently returns same Color', () {
      final category = Category(
        id: 'test-id',
        name: 'Test Category',
        iconCodePoint: '58701',
        colorValue: '0xFFFF5722',
        isDefault: false,
      );

      final color1 = category.color;
      final color2 = category.color;

      expect(color1.toARGB32(), color2.toARGB32());
    });
  });
}
