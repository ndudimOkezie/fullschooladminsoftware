import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/inventory_model.dart';
import '../controllers/inventory_controller.dart';

class AddItemPage extends StatefulWidget {
  @override
  _AddItemPageState createState() => _AddItemPageState();
}

class _AddItemPageState extends State<AddItemPage> {
  final _formKey = GlobalKey<FormState>();
  final controller = Get.find<InventoryController>();

  // Form controllers
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final quantityController = TextEditingController();
  final minStockController = TextEditingController();
  final unitPriceController = TextEditingController();
  final supplierController = TextEditingController();
  final locationController = TextEditingController();

  String selectedCategory = 'School Materials';
  String selectedUnit = 'pieces';

  final categories = [
    'School Materials',
    'Kitchen Items',
    'Toiletries',
    'Assets',
  ];

  final units = [
    'pieces',
    'bags',
    'kg',
    'liters',
    'rolls',
    'boxes',
    'sets',
  ];

  // For editing
  InventoryItem? editingItem;
  bool isEditMode = false;

  @override
  void initState() {
    super.initState();
    // Check if we're editing
    if (Get.arguments != null && Get.arguments is InventoryItem) {
      isEditMode = true;
      editingItem = Get.arguments;
      _populateFields();
    }
  }

  void _populateFields() {
    if (editingItem != null) {
      nameController.text = editingItem!.name;
      descriptionController.text = editingItem!.description;
      quantityController.text = editingItem!.quantity.toString();
      minStockController.text = editingItem!.minStockLevel.toString();
      unitPriceController.text = editingItem!.unitPrice.toString();
      supplierController.text = editingItem!.supplier ?? '';
      locationController.text = editingItem!.location ?? '';
      selectedCategory = editingItem!.category;
      selectedUnit = editingItem!.unit;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Item' : 'Add New Item'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Center(
          child: Container(
            constraints: BoxConstraints(maxWidth: 800),
            child: Card(
              elevation: 2,
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEditMode ? 'Edit Item Details' : 'Item Information',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 24),

                      // Item Name
                      TextFormField(
                        controller: nameController,
                        decoration: InputDecoration(
                          labelText: 'Item Name *',
                          hintText: 'e.g., Exercise Books',
                          prefixIcon: Icon(Icons.inventory),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter item name';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 20),

                      // Description
                      TextFormField(
                        controller: descriptionController,
                        decoration: InputDecoration(
                          labelText: 'Description *',
                          hintText: 'Brief description of the item',
                          prefixIcon: Icon(Icons.description),
                        ),
                        maxLines: 3,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter description';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 20),

                      // Category and Unit
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: selectedCategory,
                              decoration: InputDecoration(
                                labelText: 'Category *',
                                prefixIcon: Icon(Icons.category),
                              ),
                              items: categories
                                  .map((cat) => DropdownMenuItem(
                                value: cat,
                                child: Text(cat),
                              ))
                                  .toList(),
                              onChanged: (value) {
                                setState(() => selectedCategory = value!);
                              },
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: selectedUnit,
                              decoration: InputDecoration(
                                labelText: 'Unit *',
                                prefixIcon: Icon(Icons.straighten),
                              ),
                              items: units
                                  .map((unit) => DropdownMenuItem(
                                value: unit,
                                child: Text(unit),
                              ))
                                  .toList(),
                              onChanged: (value) {
                                setState(() => selectedUnit = value!);
                              },
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20),

                      // Quantity and Min Stock Level
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: quantityController,
                              decoration: InputDecoration(
                                labelText: 'Quantity *',
                                hintText: '0',
                                prefixIcon: Icon(Icons.numbers),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Required';
                                }
                                if (int.tryParse(value) == null) {
                                  return 'Invalid number';
                                }
                                return null;
                              },
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: minStockController,
                              decoration: InputDecoration(
                                labelText: 'Min Stock Level *',
                                hintText: '0',
                                prefixIcon: Icon(Icons.warning),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Required';
                                }
                                if (int.tryParse(value) == null) {
                                  return 'Invalid number';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20),

                      // Unit Price
                      TextFormField(
                        controller: unitPriceController,
                        decoration: InputDecoration(
                          labelText: 'Unit Price (₦) *',
                          hintText: '0.00',
                          prefixIcon: Icon(Icons.attach_money),
                        ),
                        keyboardType: TextInputType.numberWithOptions(decimal: true),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter unit price';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Invalid price';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 20),

                      // Supplier
                      TextFormField(
                        controller: supplierController,
                        decoration: InputDecoration(
                          labelText: 'Supplier (Optional)',
                          hintText: 'Supplier name',
                          prefixIcon: Icon(Icons.store),
                        ),
                      ),
                      SizedBox(height: 20),

                      // Location
                      TextFormField(
                        controller: locationController,
                        decoration: InputDecoration(
                          labelText: 'Storage Location (Optional)',
                          hintText: 'e.g., Main Store, Kitchen',
                          prefixIcon: Icon(Icons.location_on),
                        ),
                      ),
                      SizedBox(height: 32),

                      // Buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Get.back(),
                              child: Text('Cancel'),
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.symmetric(vertical: 16),
                              ),
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            flex: 2,
                            child: Obx(() => ElevatedButton(
                              onPressed: controller.isLoading.value
                                  ? null
                                  : _saveItem,
                              child: controller.isLoading.value
                                  ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                                  : Text(isEditMode ? 'Update Item' : 'Add Item'),
                              style: ElevatedButton.styleFrom(
                                padding: EdgeInsets.symmetric(vertical: 16),
                              ),
                            )),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _saveItem() {
    if (_formKey.currentState!.validate()) {
      int quantity = int.parse(quantityController.text);
      int minStock = int.parse(minStockController.text);

      String status = 'In Stock';
      if (quantity == 0) {
        status = 'Out of Stock';
      } else if (quantity <= minStock) {
        status = 'Low Stock';
      }

      InventoryItem item = InventoryItem(
        id: isEditMode ? editingItem!.id : DateTime.now().millisecondsSinceEpoch.toString(),
        name: nameController.text.trim(),
        description: descriptionController.text.trim(),
        category: selectedCategory,
        quantity: quantity,
        minStockLevel: minStock,
        unitPrice: double.parse(unitPriceController.text),
        unit: selectedUnit,
        dateAdded: isEditMode ? editingItem!.dateAdded : DateTime.now(),
        lastUpdated: isEditMode ? DateTime.now() : null,
        supplier: supplierController.text.trim().isEmpty
            ? null
            : supplierController.text.trim(),
        location: locationController.text.trim().isEmpty
            ? null
            : locationController.text.trim(),
        status: status,
      );

      if (isEditMode) {
        controller.updateItem(editingItem!.id!, item);
      } else {
        controller.addItem(item);
      }
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    quantityController.dispose();
    minStockController.dispose();
    unitPriceController.dispose();
    supplierController.dispose();
    locationController.dispose();
    super.dispose();
  }
}