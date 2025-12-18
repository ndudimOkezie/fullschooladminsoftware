import '../models/inventory_model.dart';
import '../providers/api_provider.dart';

class InventoryRepository {
  final ApiProvider _apiProvider = ApiProvider();

  // Get all inventory items
  Future<List<InventoryItem>> getAllItems() async {
    try {
      final response = await _apiProvider.get('/inventory/items');
      if (response['success']) {
        List<dynamic> data = response['data'];
        return data.map((item) => InventoryItem.fromJson(item)).toList();
      }
      throw Exception('Failed to load items');
    } catch (e) {
      // Return mock data for now (remove when API is ready)
      return _getMockData();
    }
  }

  // Get item by ID
  Future<InventoryItem?> getItemById(String id) async {
    try {
      final response = await _apiProvider.get('/inventory/items/$id');
      if (response['success']) {
        return InventoryItem.fromJson(response['data']);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to load item');
    }
  }

  // Create new item
  Future<bool> createItem(InventoryItem item) async {
    try {
      final response = await _apiProvider.post(
        '/inventory/items',
        data: item.toJson(),
      );
      return response['success'] ?? false;
    } catch (e) {
      throw Exception('Failed to create item');
    }
  }

  // Update item
  Future<bool> updateItem(String id, InventoryItem item) async {
    try {
      final response = await _apiProvider.put(
        '/inventory/items/$id',
        data: item.toJson(),
      );
      return response['success'] ?? false;
    } catch (e) {
      throw Exception('Failed to update item');
    }
  }

  // Delete item
  Future<bool> deleteItem(String id) async {
    try {
      final response = await _apiProvider.delete('/inventory/items/$id');
      return response['success'] ?? false;
    } catch (e) {
      throw Exception('Failed to delete item');
    }
  }

  // Get low stock items
  Future<List<InventoryItem>> getLowStockItems() async {
    try {
      final response = await _apiProvider.get('/inventory/items/low-stock');
      if (response['success']) {
        List<dynamic> data = response['data'];
        return data.map((item) => InventoryItem.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Get items by category
  Future<List<InventoryItem>> getItemsByCategory(String category) async {
    try {
      final response = await _apiProvider.get(
        '/inventory/items/category/$category',
      );
      if (response['success']) {
        List<dynamic> data = response['data'];
        return data.map((item) => InventoryItem.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Get all expenses
  Future<List<ExpenseRecord>> getAllExpenses() async {
    try {
      final response = await _apiProvider.get('/inventory/expenses');
      if (response['success']) {
        List<dynamic> data = response['data'];
        return data.map((exp) => ExpenseRecord.fromJson(exp)).toList();
      }
      return [];
    } catch (e) {
      return _getMockExpenses();
    }
  }

  // Create expense
  Future<bool> createExpense(ExpenseRecord expense) async {
    try {
      final response = await _apiProvider.post(
        '/inventory/expenses',
        data: expense.toJson(),
      );
      return response['success'] ?? false;
    } catch (e) {
      throw Exception('Failed to create expense');
    }
  }

  // Get categories with stats
  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await _apiProvider.get('/inventory/categories');
      if (response['success']) {
        List<dynamic> data = response['data'];
        return data.map((cat) => CategoryModel.fromJson(cat)).toList();
      }
      return [];
    } catch (e) {
      return _getMockCategories();
    }
  }

  // Mock data (remove when API is ready)
  List<InventoryItem> _getMockData() {
    return [
      InventoryItem(
        id: '1',
        name: 'Rice (50kg)',
        description: 'Local rice for kitchen use',
        category: 'Kitchen Items',
        quantity: 25,
        minStockLevel: 10,
        unitPrice: 32000,
        unit: 'bags',
        dateAdded: DateTime.now().subtract(Duration(days: 30)),
        supplier: 'ABC Suppliers Ltd',
        location: 'Kitchen Store',
        status: 'In Stock',
      ),
      InventoryItem(
        id: '2',
        name: 'Exercise Books',
        description: '40 leaves exercise books',
        category: 'School Materials',
        quantity: 8,
        minStockLevel: 20,
        unitPrice: 150,
        unit: 'pieces',
        dateAdded: DateTime.now().subtract(Duration(days: 15)),
        supplier: 'Stationery World',
        location: 'Main Store',
        status: 'Low Stock',
      ),
      InventoryItem(
        id: '3',
        name: 'Whiteboard Markers',
        description: 'Assorted colors',
        category: 'School Materials',
        quantity: 45,
        minStockLevel: 15,
        unitPrice: 500,
        unit: 'pieces',
        dateAdded: DateTime.now().subtract(Duration(days: 20)),
        supplier: 'Office Depot',
        location: 'Admin Office',
        status: 'In Stock',
      ),
      InventoryItem(
        id: '4',
        name: 'Toilet Paper',
        description: 'Premium quality tissue',
        category: 'Toiletries',
        quantity: 12,
        minStockLevel: 20,
        unitPrice: 1200,
        unit: 'rolls',
        dateAdded: DateTime.now().subtract(Duration(days: 5)),
        supplier: 'Hygiene Plus',
        location: 'Janitor Store',
        status: 'Low Stock',
      ),
      InventoryItem(
        id: '5',
        name: 'Projector',
        description: 'HD projector for classrooms',
        category: 'Assets',
        quantity: 3,
        minStockLevel: 2,
        unitPrice: 150000,
        unit: 'pieces',
        dateAdded: DateTime.now().subtract(Duration(days: 90)),
        supplier: 'Tech Solutions',
        location: 'ICT Lab',
        status: 'In Stock',
      ),
      InventoryItem(
        id: '6',
        name: 'Cooking Oil',
        description: '25 liters vegetable oil',
        category: 'Kitchen Items',
        quantity: 0,
        minStockLevel: 5,
        unitPrice: 18000,
        unit: 'liters',
        dateAdded: DateTime.now().subtract(Duration(days: 40)),
        supplier: 'ABC Suppliers Ltd',
        location: 'Kitchen Store',
        status: 'Out of Stock',
      ),
    ];
  }

  List<ExpenseRecord> _getMockExpenses() {
    return [
      ExpenseRecord(
        id: '1',
        itemId: '1',
        itemName: 'Rice (50kg)',
        category: 'Kitchen Items',
        amount: 320000,
        quantity: 10,
        date: DateTime.now().subtract(Duration(days: 5)),
        description: 'Restock for kitchen',
        supplier: 'ABC Suppliers Ltd',
        paymentMethod: 'Transfer',
        receiptNumber: 'RCP-001',
      ),
      ExpenseRecord(
        id: '2',
        itemId: '2',
        itemName: 'Exercise Books',
        category: 'School Materials',
        amount: 15000,
        quantity: 100,
        date: DateTime.now().subtract(Duration(days: 10)),
        description: 'Student supplies',
        supplier: 'Stationery World',
        paymentMethod: 'Cash',
        receiptNumber: 'RCP-002',
      ),
    ];
  }

  List<CategoryModel> _getMockCategories() {
    return [
      CategoryModel(
        name: 'Kitchen Items',
        description: 'Food and cooking supplies',
        icon: 'kitchen',
        itemCount: 15,
        totalValue: 850000,
      ),
      CategoryModel(
        name: 'School Materials',
        description: 'Books, stationery, and supplies',
        icon: 'book',
        itemCount: 32,
        totalValue: 125000,
      ),
      CategoryModel(
        name: 'Toiletries',
        description: 'Hygiene and cleaning supplies',
        icon: 'clean_hands',
        itemCount: 18,
        totalValue: 45000,
      ),
      CategoryModel(
        name: 'Assets',
        description: 'School equipment and furniture',
        icon: 'devices',
        itemCount: 25,
        totalValue: 2500000,
      ),
    ];
  }
}