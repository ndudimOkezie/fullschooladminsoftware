import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../auth/controllers/auth_controller.dart';

class AdminDashboard extends StatelessWidget {
  final AuthController authController = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          _buildSidebar(),

          // Main Content
          Expanded(
            child: Column(
              children: [
                // Top Bar
                _buildTopBar(),

                // Dashboard Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Admin Dashboard',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Welcome back, ${authController.userName.value}!',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        SizedBox(height: 30),

                        // Stats Cards
                        Wrap(
                          spacing: 20,
                          runSpacing: 20,
                          children: [
                            _buildStatCard(
                              'Total Students',
                              '450',
                              Icons.people,
                              Colors.blue,
                            ),
                            _buildStatCard(
                              'Total Staff',
                              '45',
                              Icons.badge,
                              Colors.green,
                            ),
                            _buildStatCard(
                              'Pending Payments',
                              '₦2.5M',
                              Icons.payment,
                              Colors.orange,
                            ),
                            _buildStatCard(
                              'Low Stock Items',
                              '12',
                              Icons.inventory,
                              Colors.red,
                            ),
                          ],
                        ),
                        SizedBox(height: 40),

                        // Quick Actions
                        Text(
                          'Quick Actions',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 20),
                        Wrap(
                          spacing: 20,
                          runSpacing: 20,
                          children: [
                            _buildActionCard(
                              'Inventory Management',
                              'Manage school items and stock',
                              Icons.inventory_2,
                              Colors.purple,
                                  () => Get.toNamed(AppRoutes.INVENTORY_DASHBOARD),
                            ),
                            _buildActionCard(
                              'Payroll System',
                              'Manage staff salaries',
                              Icons.account_balance_wallet,
                              Colors.teal,
                                  () => Get.toNamed(AppRoutes.PAYROLL_DASHBOARD),
                            ),
                            _buildActionCard(
                              'Fees Management',
                              'Track student payments',
                              Icons.money,
                              Colors.indigo,
                                  () => Get.toNamed(AppRoutes.FEES_DASHBOARD),
                            ),
                            _buildActionCard(
                              'School Calendar',
                              'View and manage events',
                              Icons.calendar_today,
                              Colors.pink,
                                  () => Get.toNamed(AppRoutes.CALENDAR),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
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
          // Logo Section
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

          // Menu Items
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildSidebarItem(
                  'Dashboard',
                  Icons.dashboard,
                  AppRoutes.ADMIN_DASHBOARD,
                  isActive: true,
                ),
                _buildSidebarItem(
                  'Inventory',
                  Icons.inventory,
                  AppRoutes.INVENTORY_DASHBOARD,
                ),
                _buildSidebarItem(
                  'Payroll',
                  Icons.account_balance_wallet,
                  AppRoutes.PAYROLL_DASHBOARD,
                ),
                _buildSidebarItem(
                  'Fees Management',
                  Icons.payment,
                  AppRoutes.FEES_DASHBOARD,
                ),
                _buildSidebarItem(
                  'Calendar',
                  Icons.calendar_today,
                  AppRoutes.CALENDAR,
                ),
                _buildSidebarItem(
                  'Website',
                  Icons.web,
                  AppRoutes.WEBSITE_HOME,
                ),
                Divider(color: Colors.white24),
                _buildSidebarItem(
                  'Settings',
                  Icons.settings,
                  AppRoutes.SETTINGS,
                ),
              ],
            ),
          ),

          // Logout Button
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
      leading: Icon(
        icon,
        color: isActive ? Colors.white : Colors.white70,
      ),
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
            'Admin Panel',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.notifications),
                onPressed: () {},
              ),
              SizedBox(width: 12),
              CircleAvatar(
                child: Text('A'),
                backgroundColor: Colors.blue,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      width: 240,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 32),
          ),
          SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(String title, String description, IconData icon,
      Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 280,
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              description,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}