import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/inventory_controller.dart';
import '../widgets/item_card.dart';
import 'package:intl/intl.dart';

class InventoryDashboard extends StatelessWidget {
  final InventoryController controller = Get.put(InventoryController());
  final AuthController authController = Get.put(AuthController());
  final currencyFormat = NumberFormat.currency(symbol: '₦', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          _buildSidebar(),
          Expanded(
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: Obx(() {
                    if (controller.isLoading.value && controller.items.isEmpty) {
                      return Center(child: CircularProgressIndicator());
                    }

                    return RefreshIndicator(
                      onRefresh: () => controller.loadItems(),
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildHeader(),
                            SizedBox(height: 30),
                            _buildStatsCards(),
                            SizedBox(height: 30),
                            _buildSearchAndFilters(),
                            SizedBox(height: 20),
                            _buildActionButtons(),
                            SizedBox(height: 30),
                            _buildItemsSection(),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 260,
      color: Color(0xFF1E293B),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(24),
            child: Row(
              children: [
                Icon(Icons.school, color: Colors.white, size: 32),
                SizedBox(width: 12),
                Text(
                  'School MS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Divider(color: Colors.white24, thickness: 1),
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildSidebarItem('Dashboard', Icons.dashboard, AppRoutes.ADMIN_DASHBOARD),
                _buildSidebarItem('Inventory', Icons.inventory, AppRoutes.INVENTORY_DASHBOARD, isActive: true),
                _buildSidebarItem('Payroll', Icons.account_balance_wallet, AppRoutes.PAYROLL_DASHBOARD),
                _buildSidebarItem('Fees Management', Icons.payment, AppRoutes.FEES_DASHBOARD),
                _buildSidebarItem('Calendar', Icons.calendar_today, AppRoutes.CALENDAR),
                _buildSidebarItem('Website', Icons.web, AppRoutes.WEBSITE_HOME),
                Divider(color: Colors.white24),
                _buildSidebarItem('Settings', Icons.settings, AppRoutes.SETTINGS),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: () => authController.logout(),
              icon: Icon(Icons.logout),
              label: Text('Logout'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                minimumSize: Size(double.infinity, 45),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(String title, IconData icon, String route, {bool isActive = false}) {
    return ListTile(
      leading: Icon(icon, color: isActive ? Colors.white : Colors.white70),
      title: Text(
        title,
        style: TextStyle(
          color: isActive ? Colors.white : Colors.white70,
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      tileColor: isActive ? Colors.white.withOpacity(0.1) : null,
      onTap: () => Get.toNamed(route),
    );
  }

  Widget _buildTopBar() {
    return Container(
      height: 70,
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Inventory Management',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          Row(
            children: [
              // Alerts badge
              Obx(() {
                int alertCount = controller.lowStockCount.value + controller.outOfStockCount.value;
                return Stack(
                  children: [
                    IconButton(
                      icon: Icon(Icons.notifications),
                      onPressed: () => _showAlertsDialog(),
                    ),
                    if (alertCount > 0)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          padding: EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '$alertCount',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              }),
              SizedBox(width: 12),
              CircleAvatar(child: Text('A'), backgroundColor: Colors.blue),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Inventory Overview',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Manage and track all school items',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
            ),
          ],
        ),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: () => controller.exportToCSV(),
              icon: Icon(Icons.download),
              label: Text('Export'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              ),
            ),
            SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: () => Get.toNamed(AppRoutes.INVENTORY_ADD),
              icon: Icon(Icons.add),
              label: Text('Add Item'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsCards() {
    return Obx(() => Wrap(
      spacing: 20,
      runSpacing: 20,
      children: [
        _buildStatCard(
          'Total Items',
          '${controller.totalItems.value}',
          Icons.inventory,
          Colors.blue,
          subtitle: 'In inventory',
        ),
        _buildStatCard(
          'Low Stock',
          '${controller.lowStockCount.value}',
          Icons.warning,
          Colors.orange,
          subtitle: 'Need attention',
        ),
        _buildStatCard(
          'Out of Stock',
          '${controller.outOfStockCount.value}',
          Icons.error,
          Colors.red,
          subtitle: 'Urgent',
        ),
        _buildStatCard(
          'Total Value',
          currencyFormat.format(controller.totalValue.value),
          Icons.attach_money,
          Colors.green,
          subtitle: 'Inventory worth',
        ),
      ],
    ));
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, {String? subtitle}) {
    return Container(
      width: 240,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
            ],
          ),
          SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
          SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          if (subtitle != null) ...[
            SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    onChanged: (value) => controller.searchItems(value),
                    decoration: InputDecoration(
                      hintText: 'Search items...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Obx(() => DropdownButtonFormField<String>(
                    value: controller.selectedCategory.value,
                    decoration: InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    items: ['All', 'Kitchen Items', 'School Materials', 'Toiletries', 'Assets']
                        .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                        .toList(),
                    onChanged: (value) => controller.filterByCategory(value!),
                  )),
                ),
                SizedBox(width: 15),
                Expanded(
                  child: Obx(() => DropdownButtonFormField<String>(
                    value: controller.selectedStatus.value,
                    decoration: InputDecoration(
                      labelText: 'Status',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    items: ['All', 'In Stock', 'Low Stock', 'Out of Stock']
                        .map((status) => DropdownMenuItem(value: status, child: Text(status)))
                        .toList(),
                    onChanged: (value) => controller.filterByStatus(value!),
                  )),
                ),
                SizedBox(width: 16),
                IconButton(
                  icon: Icon(Icons.clear),
                  onPressed: () => controller.clearFilters(),
                  tooltip: 'Clear filters',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Wrap(
      spacing: 12,
      children: [
        ElevatedButton.icon(
          onPressed: () => Get.toNamed(AppRoutes.INVENTORY_STOCK),
          icon: Icon(Icons.trending_down),
          label: Text('Stock Levels'),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
        ),
        ElevatedButton.icon(
          onPressed: () => Get.toNamed(AppRoutes.INVENTORY_EXPENSES),
          icon: Icon(Icons.receipt),
          label: Text('Expenses'),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
        ),
        ElevatedButton.icon(
          onPressed: () => controller.generateReport(),
          icon: Icon(Icons.analytics),
          label: Text('Generate Report'),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
        ),
      ],
    );
  }

  Widget _buildItemsSection() {
    return Obx(() {
      if (controller.filteredItems.isEmpty) {
        return Center(
          child: Column(
            children: [
              SizedBox(height: 50),
              Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'No items found',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            ],
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Items (${controller.filteredItems.length})',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 0.85,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: controller.filteredItems.length,
            itemBuilder: (context, index) {
              return ItemCard(item: controller.filteredItems[index]);
            },
          ),
        ],
      );
    });
  }

  void _showAlertsDialog() {
    Get.dialog(
      AlertDialog(
        title: Text('Stock Alerts'),
        content: Container(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (controller.lowStockCount.value > 0) ...[
                Text('Low Stock Items:', style: TextStyle(fontWeight: FontWeight.bold)),
                ...controller.getLowStockItems().map((item) => ListTile(
                  leading: Icon(Icons.warning, color: Colors.orange),
                  title: Text(item.name),
                  subtitle: Text('${item.quantity} ${item.unit} remaining'),
                )),
              ],
              if (controller.outOfStockCount.value > 0) ...[
                SizedBox(height: 16),
                Text('Out of Stock Items:', style: TextStyle(fontWeight: FontWeight.bold)),
                ...controller.getOutOfStockItems().map((item) => ListTile(
                  leading: Icon(Icons.error, color: Colors.red),
                  title: Text(item.name),
                  subtitle: Text('Out of stock'),
                )),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }
}