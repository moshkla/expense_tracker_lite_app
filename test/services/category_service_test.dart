import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker_lite_app/models/category.dart';
import 'package:expense_tracker_lite_app/services/category_service.dart';
import 'package:hive/hive.dart';
import 'package:hive_test/hive_test.dart';

void main() {
  late CategoryService categoryService;
  late Box categoriesBox;

  setUp(() async {
    // Setup in-memory Hive for testing
    await setUpTestHive();
    categoriesBox = await Hive.openBox('categories');
    
    // Initialize with default categories
    if (categoriesBox.isEmpty) {
      final defaultCategories = Category.getDefaultCategories();
      for (final category in defaultCategories) {
        await categoriesBox.add(category.toMap());
      }
    }
    
    categoryService = CategoryService();
  });

  tearDown(() async {
    await categoriesBox.clear();
    await categoriesBox.close();
    await tearDownTestHive();
  });

  group('CategoryService', () {
    test('getAllCategories returns default categories on first run', () async {
      final categories = await categoryService.getAllCategories();

      expect(categories.length, 7);
      expect(categories.any((c) => c.name == 'Groceries'), true);
      expect(categories.any((c) => c.name == 'Gas'), true);
      expect(categories.any((c) => c.name == 'Entertainment'), true);
      expect(categories.any((c) => c.name == 'Shopping'), true);
      expect(categories.any((c) => c.name == 'News Paper'), true);
      expect(categories.any((c) => c.name == 'Transport'), true);
      expect(categories.any((c) => c.name == 'Rent'), true);
    });

    test('addCategory adds a new category successfully', () async {
      final initialCount = (await categoryService.getAllCategories()).length;
      
      final newCategory = Category(
        id: 'test-category-1',
        name: 'Test Category',
        iconCodePoint: '58701',
        colorValue: '0xFFFF5722',
        isDefault: false,
      );

      await categoryService.addCategory(newCategory);

      final categories = await categoryService.getAllCategories();
      expect(categories.length, initialCount + 1);
      expect(categories.any((c) => c.id == 'test-category-1'), true);
    });

    test('getCategoryById returns correct category', () async {
      final categories = await categoryService.getAllCategories();
      final firstCategory = categories.first;

      final retrieved = await categoryService.getCategoryById(firstCategory.id);

      expect(retrieved, isNotNull);
      expect(retrieved!.id, firstCategory.id);
      expect(retrieved.name, firstCategory.name);
    });

    test('getCategoryById returns null for non-existent category', () async {
      final retrieved = await categoryService.getCategoryById('non-existent-id');

      expect(retrieved, isNull);
    });

    test('updateCategory updates existing category', () async {
      final categories = await categoryService.getAllCategories();
      final categoryToUpdate = categories.first;
      final index = await categoryService.getCategoryIndexById(categoryToUpdate.id);

      final updatedCategory = Category(
        id: categoryToUpdate.id,
        name: 'Updated Name',
        iconCodePoint: categoryToUpdate.iconCodePoint,
        colorValue: categoryToUpdate.colorValue,
        isDefault: categoryToUpdate.isDefault,
      );

      await categoryService.updateCategory(index!, updatedCategory);

      final retrieved = await categoryService.getCategoryById(categoryToUpdate.id);
      expect(retrieved!.name, 'Updated Name');
    });

    test('deleteCategory removes non-default category', () async {
      final newCategory = Category(
        id: 'test-delete',
        name: 'Delete Me',
        iconCodePoint: '58701',
        colorValue: '0xFFFF5722',
        isDefault: false,
      );

      await categoryService.addCategory(newCategory);
      final beforeDelete = await categoryService.getAllCategories();
      final index = await categoryService.getCategoryIndexById('test-delete');
      
      await categoryService.deleteCategory(index!);

      final afterDelete = await categoryService.getAllCategories();
      expect(afterDelete.length, beforeDelete.length - 1);
      expect(afterDelete.any((c) => c.id == 'test-delete'), false);
    });

    test('deleteCategory does not remove default category', () async {
      final categories = await categoryService.getAllCategories();
      final defaultCategory = categories.firstWhere((c) => c.isDefault);
      final index = await categoryService.getCategoryIndexById(defaultCategory.id);

      await categoryService.deleteCategory(index!);

      final afterDelete = await categoryService.getAllCategories();
      expect(afterDelete.any((c) => c.id == defaultCategory.id), true);
    });

    test('default categories have correct properties', () async {
      final categories = await categoryService.getAllCategories();

      for (final category in categories) {
        expect(category.id, isNotEmpty);
        expect(category.name, isNotEmpty);
        expect(category.iconCodePoint, isNotEmpty);
        expect(category.colorValue, isNotEmpty);
        expect(category.isDefault, true);
      }
    });

    test('categories persist across service instances', () async {
      final newCategory = Category(
        id: 'persist-test',
        name: 'Persistent Category',
        iconCodePoint: '58701',
        colorValue: '0xFFFF5722',
        isDefault: false,
      );

      await categoryService.addCategory(newCategory);

      // Create new service instance
      final newService = CategoryService();
      final categories = await newService.getAllCategories();

      expect(categories.any((c) => c.id == 'persist-test'), true);
    });

    test('Category.getDefaultCategories returns 7 categories', () {
      final defaults = Category.getDefaultCategories();
      expect(defaults.length, 7);
    });

    test('custom categories can have different icons and colors', () async {
      final category1 = Category(
        id: 'custom-1',
        name: 'Custom 1',
        iconCodePoint: '58701',
        colorValue: '0xFFFF5722',
        isDefault: false,
      );

      final category2 = Category(
        id: 'custom-2',
        name: 'Custom 2',
        iconCodePoint: '59574',
        colorValue: '0xFF4CAF50',
        isDefault: false,
      );

      await categoryService.addCategory(category1);
      await categoryService.addCategory(category2);

      final retrieved1 = await categoryService.getCategoryById('custom-1');
      final retrieved2 = await categoryService.getCategoryById('custom-2');

      expect(retrieved1!.iconCodePoint, '58701');
      expect(retrieved1.colorValue, '0xFFFF5722');
      expect(retrieved2!.iconCodePoint, '59574');
      expect(retrieved2.colorValue, '0xFF4CAF50');
    });
  });
}
