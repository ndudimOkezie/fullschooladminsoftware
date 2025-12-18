import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/inventory_model.dart';
import '../../../data/repositories/inventory_repository.dart';

class InventoryController extends GetxController {
  final InventoryRepository _repository = InventoryRepository();

  // Observable lists
  var items = <InventoryItem>[].obs;
  var filteredItems = <InventoryItem>[].obs;
  var expenses = <ExpenseRecord>[].obs;
  var categories = <CategoryModel>[].obs;

  // Loading states
  var isLoading = false.obs;
  var isLoadingExpenses = false.obs;

  // Search and filter
  var searchQuery = ''.obs;
  var selectedCategory = 'All'.obs;
  var selectedStatus = 'All'.obs;

  // Stats
  var totalItems = 0.obs;
  var lowStockCount = 0.obs;
  var outOfStockCount = 0.obs;
  var totalValue = 0.0.obs;
  var totalExpenses = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    loadItems();
    loadExpenses();
    loadCategories();
  }

  // Load all items
  Future<void> loadItems() async {
    try {
      isLoading.value = true;
      items.value = await _repository.getAllItems();
      filteredItems.value = items;
      _calculateStats();
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'Error',
        'Failed to load items: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Load expenses
  Future<void> loadExpenses() async {
    try {
      isLoadingExpenses.value = true;
      expenses.value = await _repository.getAllExpenses();
      _calculateTotalExpenses();
      isLoadingExpenses.value = false;
    } catch (e) {
      isLoadingExpenses.value = false;
    }
  }

  // Load categories
  Future<void> loadCategories() async {
    try {
      categories.value = await _repository.getCategories();
    } catch (e) {
      print('Error loading categories: $e');
    }
  }

  // Add new item
  Future<void> addItem(InventoryItem item) async {
    try {
      isLoading.value = true;

      // In real app, call API
      bool success = await _repository.createItem(item);

      if (success) {
        // For mock, just add to local list
        items.add(item);
        applyFilters();
        _calculateStats();

        Get.back();
        Get.snackbar(
          'Success',
          'Item added successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }

      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'Error',
        'Failed to add item: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Update item
  Future<void> updateItem(String id, InventoryItem updatedItem) async {
    try {
      isLoading.value = true;

      bool success = await _repository.updateItem(id, updatedItem);

      if (success) {
        int index = items.indexWhere((item) => item.id == id);
        if (index != -1) {
          items[index] = updatedItem;
          applyFilters();
          _calculateStats();
        }

        Get.back();
        Get.snackbar(
          'Success',
          'Item updated successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }

      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'Error',
        'Failed to update item',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Delete item
  Future<void> deleteItem(String id) async {
    try {
      Get.defaultDialog(
        title: 'Confirm Delete',
        middleText: 'Are you sure you want to delete this item?',
        textConfirm: 'Delete',
        textCancel: 'Cancel',
        confirmTextColor: Colors.white,
        buttonColor: Colors.red,
        onConfirm: () async {
          Get.back();

          isLoading.value = true;
          bool success = await _repository.deleteItem(id);

          if (success) {
            items.removeWhere((item) => item.id == id);
            applyFilters();
            _calculateStats();

            Get.snackbar(
              'Success',
              'Item deleted successfully',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.green,
              colorText: Colors.white,
            );
          }

          isLoading.value = false;
        },
      );
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'Error',
        'Failed to delete item',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Add expense
  Future<void> addExpense(ExpenseRecord expense) async {
    try {
      isLoadingExpenses.value = true;

      bool success = await _repository.createExpense(expense);

      if (success) {
        expenses.add(expense);
        _calculateTotalExpenses();

        Get.back();
        Get.snackbar(
          'Success',
          'Expense recorded successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }

      isLoadingExpenses.value = false;
    } catch (e) {
      isLoadingExpenses.value = false;
      Get.snackbar(
        'Error',
        'Failed to record expense',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Search items
  void searchItems(String query) {
    searchQuery.value = query;
    applyFilters();
  }

  // Filter by category
  void filterByCategory(String category) {
    selectedCategory.value = category;
    applyFilters();
  }

  // Filter by status
  void filterByStatus(String status) {
    selectedStatus.value = status;
    applyFilters();
  }

  // Apply all filters
  void applyFilters() {
    filteredItems.value = items.where((item) {
      bool matchesSearch = searchQuery.value.isEmpty ||
          item.name.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
          item.description.toLowerCase().contains(searchQuery.value.toLowerCase());

      bool matchesCategory = selectedCategory.value == 'All' ||
          item.category == selectedCategory.value;

      bool matchesStatus = selectedStatus.value == 'All' ||
          item.status == selectedStatus.value;

      return matchesSearch && matchesCategory && matchesStatus;
    }).toList();
  }

  // Clear all filters
  void clearFilters() {
    searchQuery.value = '';
    selectedCategory.value = 'All';
    selectedStatus.value = 'All';
    filteredItems.value = items;
  }

  // Get low stock items
  List<InventoryItem> getLowStockItems() {
    return items.where((item) => item.isLowStock).toList();
  }

  // Get out of stock items
  List<InventoryItem> getOutOfStockItems() {
    return items.where((item) => item.isOutOfStock).toList();
  }

  // Calculate statistics
  void _calculateStats() {
    totalItems.value = items.length;
    lowStockCount.value = items.where((item) => item.isLowStock).length;
    outOfStockCount.value = items.where((item) => item.isOutOfStock).length;
    totalValue.value = items.fold(0, (sum, item) => sum + item.totalValue);
  }

  // Calculate total expenses
  void _calculateTotalExpenses() {
    totalExpenses.value = expenses.fold(0, (sum, exp) => sum + exp.amount);
  }

  // Export to CSV (placeholder)
  Future<void> exportToCSV() async {
    Get.snackbar(
      'Export',
      'Exporting to CSV... (Feature coming soon)',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Generate report (placeholder)
  Future<void> generateReport() async {
    Get.snackbar(
      'Report',
      'Generating report... (Feature coming soon)',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Update stock quantity
  Future<void> updateStock(String id, int newQuantity) async {
    try {
      int index = items.indexWhere((item) => item.id == id);
      if (index != -1) {
        InventoryItem item = items[index];
        String newStatus = 'In Stock';

        if (newQuantity == 0) {
          newStatus = 'Out of Stock';
        } else if (newQuantity <= item.minStockLevel) {
          newStatus = 'Low Stock';
        }

        InventoryItem updatedItem = item.copyWith(
          quantity: newQuantity,
          status: newStatus,
          lastUpdated: DateTime.now(),
        );

        await updateItem(id, updatedItem);
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update stock',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}