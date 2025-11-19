import 'package:hive_flutter/hive_flutter.dart';
import '../models/category.dart';

class CategoryService {
  static const String _categoriesBoxName = 'categories';
  static Box<Map>? _categoriesBox;

  // Initialize categories box
  static Future<void> init() async {
    _categoriesBox = await Hive.openBox<Map>(_categoriesBoxName);
    
    // Initialize with default categories if empty
    if (_categoriesBox!.isEmpty) {
      final defaultCategories = Category.getDefaultCategories();
      for (final category in defaultCategories) {
        await _categoriesBox!.add(category.toMap());
      }
    }
  }

  // Get all categories
  Future<List<Category>> getAllCategories() async {
    final box = _categoriesBox!;
    final categories = <Category>[];
    
    for (var i = 0; i < box.length; i++) {
      final map = box.getAt(i);
      if (map != null) {
        categories.add(Category.fromMap(Map<String, dynamic>.from(map)));
      }
    }
    
    return categories;
  }

  // Add category
  Future<void> addCategory(Category category) async {
    final box = _categoriesBox!;
    await box.add(category.toMap());
  }

  // Update category
  Future<void> updateCategory(int index, Category category) async {
    final box = _categoriesBox!;
    await box.putAt(index, category.toMap());
  }

  // Delete category (only custom categories)
  Future<void> deleteCategory(int index) async {
    final box = _categoriesBox!;
    final map = box.getAt(index);
    if (map != null) {
      final category = Category.fromMap(Map<String, dynamic>.from(map));
      if (!category.isDefault) {
        await box.deleteAt(index);
      }
    }
  }

  // Find category by ID
  Future<Category?> getCategoryById(String id) async {
    final categories = await getAllCategories();
    try {
      return categories.firstWhere((cat) => cat.id == id);
    } catch (e) {
      return null;
    }
  }

  // Find category index by ID
  Future<int?> getCategoryIndexById(String id) async {
    final box = _categoriesBox!;
    for (var i = 0; i < box.length; i++) {
      final map = box.getAt(i);
      if (map != null) {
        final category = Category.fromMap(Map<String, dynamic>.from(map));
        if (category.id == id) {
          return i;
        }
      }
    }
    return null;
  }
}
