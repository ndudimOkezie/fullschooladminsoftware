import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../data/models/inventory_model.dart';
import '../../../app/routes/app_routes.dart';
import '../controllers/inventory_controller.dart';

class ItemCard extends StatelessWidget {
  final InventoryItem item;
  final currencyFormat = NumberFormat.currency(symbol: '₦', decimalDigits: 0);

  ItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _showItemDetails(context),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with status badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildCategoryIcon(),
                  _buildStatusBadge(),
                ],
              ),
              SizedBox(height: 12),

              // Item name
              Text(
                item.name,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 4),

              // Category
              Text(
                item.category,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              Spacer(),

              // Quantity
              Row(
                children: [
                  Icon(Icons.inventory_2, size: 16, color: Colors.grey),
                  SizedBox(width: 4),
                  Text(
                    '${item.quantity} ${item.unit}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),

              // Price
              Text(
                currencyFormat.format(item.unitPrice),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              SizedBox(height: 8),

              // Actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _editItem(),
                      icon: Icon(Icons.edit, size: 16),
                      label: Text('Edit', style: TextStyle(fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  IconButton(
                    onPressed: () => _deleteItem(),
                    icon: Icon(Icons.delete, size: 20, color: Colors.red),
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryIcon() {
    IconData icon;
    Color color;

    switch (item.category) {
      case 'Kitchen Items':
        icon = Icons.kitchen;
        color = Colors.orange;
        break;
      case 'School Materials':
        icon = Icons.book;
        color = Colors.purple;
        break;
      case 'Toiletries':
        icon = Icons.clean_hands;
        color = Colors.teal;
        break;
      case 'Assets':
        icon = Icons.devices;
        color = Colors.indigo;
        break;
      default:
        icon = Icons.inventory;
        color = Colors.grey;
    }

    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }

  Widget _buildStatusBadge() {
    Color color;
    String status = item.status;

    if (item.isOutOfStock) {
      color = Colors.red;
      status = 'Out of Stock';
    } else if (item.isLowStock) {
      color = Colors.orange;
      status = 'Low Stock';
    } else {
      color = Colors.green;
      status = 'In Stock';
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showItemDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item.name),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Description', item.description),
              _buildDetailRow('Category', item.category),
              _buildDetailRow('Quantity', '${item.quantity} ${item.unit}'),
              _buildDetailRow('Min Stock Level', '${item.minStockLevel} ${item.unit}'),
              _buildDetailRow('Unit Price', currencyFormat.format(item.unitPrice)),
              _buildDetailRow('Total Value', currencyFormat.format(item.totalValue)),
              if (item.supplier != null)
                _buildDetailRow('Supplier', item.supplier!),
              if (item.location != null)
                _buildDetailRow('Location', item.location!),
              _buildDetailRow('Status', item.status),
              _buildDetailRow(
                'Date Added',
                DateFormat('MMM dd, yyyy').format(item.dateAdded),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              _editItem();
            },
            child: Text('Edit Item'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: Colors.grey.shade800),
            ),
          ),
        ],
      ),
    );
  }

  void _editItem() {
    Get.toNamed(
      '${AppRoutes.INVENTORY_DASHBOARD}/edit',
      arguments: item,
    );
  }

  void _deleteItem() {
    final controller = Get.find<InventoryController>();
    controller.deleteItem(item.id!);
  }
}