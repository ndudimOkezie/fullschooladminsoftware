import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:school_management_system/app/routes/app_routes.dart';
import 'package:school_management_system/modules/auth/controllers/auth_controller.dart';
import 'package:school_management_system/modules/fees/controllers/FeesController.dart';
import 'package:school_management_system/data/models/FeesModel.dart';


class FeesDashboard extends StatelessWidget {
  final FeesController controller = Get.put(FeesController());
  final AuthController authController = Get.find<AuthController>();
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
                    if (controller.isLoading.value &&
                        controller.feeRecords.isEmpty) {
                      return Center(child: CircularProgressIndicator());
                    }

                    return RefreshIndicator(
                      onRefresh: () async {
                        await controller.loadFeeRecords();
                        await controller.loadStatistics();
                      },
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
                            _buildFeeRecordsTable(),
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
                _buildSidebarItem(
                    'Dashboard', Icons.dashboard, AppRoutes.ADMIN_DASHBOARD),
                _buildSidebarItem(
                    'Inventory', Icons.inventory, AppRoutes.INVENTORY_DASHBOARD),
                _buildSidebarItem('Payroll', Icons.account_balance_wallet,
                    AppRoutes.PAYROLL_DASHBOARD),
                _buildSidebarItem('Fees Management', Icons.payment,
                    AppRoutes.FEES_DASHBOARD,
                    isActive: true),
                _buildSidebarItem(
                    'Calendar', Icons.calendar_today, AppRoutes.CALENDAR),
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

  Widget _buildSidebarItem(String title, IconData icon, String route,
      {bool isActive = false}) {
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
            'Fees Management',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          Row(
            children: [
              Obx(() {
                int overdue = controller.overdueCount.value;
                return Stack(
                  children: [
                    IconButton(
                      icon: Icon(Icons.notifications),
                      onPressed: () => _showOverdueDialog(),
                    ),
                    if (overdue > 0)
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
                            '$overdue',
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
              'Fees Management',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Track student fee payments and collections',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
            ),
          ],
        ),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: () => _showPaymentHistoryDialog(),
              icon: Icon(Icons.history),
              label: Text('Payment History'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              ),
            ),
            SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: () => controller.generateFeeRecords(),
              icon: Icon(Icons.add_circle),
              label: Text('Generate Fees'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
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
          'Total Students',
          '${controller.totalStudents.value}',
          Icons.people,
          Colors.blue,
          subtitle: 'Active students',
        ),
        _buildStatCard(
          'Total Fees',
          currencyFormat.format(controller.totalFeeAmount.value),
          Icons.account_balance,
          Colors.indigo,
          subtitle: 'Expected amount',
        ),
        _buildStatCard(
          'Collected',
          currencyFormat.format(controller.totalCollected.value),
          Icons.check_circle,
          Colors.green,
          subtitle:
          '${((controller.totalCollected.value / (controller.totalFeeAmount.value > 0 ? controller.totalFeeAmount.value : 1)) * 100).toStringAsFixed(1)}% collected',
        ),
        _buildStatCard(
          'Outstanding',
          currencyFormat.format(controller.totalOutstanding.value),
          Icons.error,
          Colors.red,
          subtitle: '${controller.unpaidCount.value} unpaid',
        ),
      ],
    ));
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color,
      {String? subtitle}) {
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
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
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
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: TextField(
                onChanged: (value) => controller.searchFeeRecords(value),
                decoration: InputDecoration(
                  hintText: 'Search by student name or admission number...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Obx(() => DropdownButtonFormField<String>(
                value: controller.selectedClass.value,
                decoration: InputDecoration(
                  labelText: 'Class',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items: [
                  'All',
                  'JSS 1',
                  'JSS 2',
                  'JSS 3',
                  'SS 1',
                  'SS 2',
                  'SS 3'
                ]
                    .map((cls) =>
                    DropdownMenuItem(value: cls, child: Text(cls)))
                    .toList(),
                onChanged: (value) => controller.filterByClass(value!),
              )),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Obx(() => DropdownButtonFormField<String>(
                value: controller.selectedStatus.value,
                decoration: InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items: ['All', 'Paid', 'Partially Paid', 'Unpaid', 'Overdue']
                    .map((status) =>
                    DropdownMenuItem(value: status, child: Text(status)))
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
      ),
    );
  }

  Widget _buildActionButtons() {
    return Wrap(
      spacing: 12,
      children: [
        ElevatedButton.icon(
          onPressed: () => Get.snackbar('Export', 'Exporting... (Coming soon)'),
          icon: Icon(Icons.download),
          label: Text('Export Report'),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
        ),
        ElevatedButton.icon(
          onPressed: () => Get.snackbar('Reminder', 'Sending reminders... (Coming soon)'),
          icon: Icon(Icons.email),
          label: Text('Send Reminders'),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
        ),
      ],
    );
  }

  Widget _buildFeeRecordsTable() {
    return Obx(() {
      if (controller.filteredFeeRecords.isEmpty) {
        return Center(
          child: Column(
            children: [
              SizedBox(height: 50),
              Icon(Icons.receipt_long, size: 80, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'No fee records found',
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
            'Fee Records (${controller.filteredFeeRecords.length})',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          Card(
            child: SizedBox(
              width: double.infinity,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 20,
                  columns: [
                    DataColumn(label: Text('Student Name')),
                    DataColumn(label: Text('Admission No.')),
                    DataColumn(label: Text('Class')),
                    DataColumn(label: Text('Total Fee')),
                    DataColumn(label: Text('Paid')),
                    DataColumn(label: Text('Balance')),
                    DataColumn(label: Text('Status')),
                    DataColumn(label: Text('Due Date')),
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: controller.filteredFeeRecords.map((record) {
                    return DataRow(
                      cells: [
                        DataCell(Text(record.studentName)),
                        DataCell(Text(record.admissionNumber)),
                        DataCell(Text(record.classLevel)),
                        DataCell(Text(currencyFormat.format(record.totalFeeAmount))),
                        DataCell(Text(currencyFormat.format(record.amountPaid))),
                        DataCell(
                          Text(
                            currencyFormat.format(record.balance),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: record.balance > 0 ? Colors.red : Colors.green,
                            ),
                          ),
                        ),
                        DataCell(_buildStatusBadge(record.status)),
                        DataCell(Text(DateFormat('MMM dd, yyyy')
                            .format(record.dueDate))),
                        DataCell(
                          Row(
                            children: [
                              if (!record.isPaid)
                                ElevatedButton.icon(
                                  onPressed: () =>
                                      controller.showPaymentDialog(record),
                                  icon: Icon(Icons.payment, size: 16),
                                  label: Text('Pay'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                  ),
                                ),
                              if (!record.isPaid) SizedBox(width: 8),
                              IconButton(
                                onPressed: () => _viewDetails(record),
                                icon: Icon(Icons.visibility, size: 18),
                                padding: EdgeInsets.zero,
                                constraints: BoxConstraints(),
                                tooltip: 'View Details',
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status) {
      case 'Paid':
        color = Colors.green;
        break;
      case 'Partially Paid':
        color = Colors.orange;
        break;
      case 'Overdue':
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _viewDetails(record) {
    Get.dialog(
      AlertDialog(
        title: Text('Fee Details'),
        content: Container(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow('Student:', record.studentName),
              _detailRow('Admission No:', record.admissionNumber),
              _detailRow('Class:', record.classLevel),
              _detailRow('Term:', record.term),
              _detailRow('Session:', record.academicSession),
              Divider(thickness: 2),
              _detailRow('Total Fee:',
                  currencyFormat.format(record.totalFeeAmount)),
              _detailRow(
                  'Amount Paid:', currencyFormat.format(record.amountPaid)),
              _detailRow('Balance:', currencyFormat.format(record.balance),
                  bold: true),
              Divider(thickness: 2),
              _detailRow('Status:', record.status),
              _detailRow(
                  'Due Date:', DateFormat('MMM dd, yyyy').format(record.dueDate)),
              if (record.lastPaymentDate != null)
                _detailRow('Last Payment:',
                    DateFormat('MMM dd, yyyy').format(record.lastPaymentDate!)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Close'),
          ),
          if (!record.isPaid)
            ElevatedButton(
              onPressed: () {
                Get.back();
                controller.showPaymentDialog(record);
              },
              child: Text('Make Payment'),
            ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade700,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              fontSize: bold ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }

  void _showOverdueDialog() {
    var overdue = controller.getOverdueRecords();
    Get.dialog(
      AlertDialog(
        title: Text('Overdue Payments'),
        content: Container(
          width: 400,
          child: overdue.isEmpty
              ? Text('No overdue payments')
              : Column(
            mainAxisSize: MainAxisSize.min,
            children: overdue
                .map((record) => ListTile(
              leading: Icon(Icons.error, color: Colors.red),
              title: Text(record.studentName),
              subtitle: Text(
                  'Balance: ${currencyFormat.format(record.balance)}'),
            ))
                .toList(),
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

  void _showPaymentHistoryDialog() {
    Get.dialog(
      AlertDialog(
        title: Text('Payment History'),
        content: Container(
          width: 600,
          child: Obx(() {
            if (controller.paymentHistory.isEmpty) {
              return Text('No payment history available');
            }

            return SingleChildScrollView(
              child: Column(
                children: controller.paymentHistory.map((payment) {
                  return ListTile(
                    leading: Icon(
                      payment.isSuccessful
                          ? Icons.check_circle
                          : Icons.error,
                      color: payment.isSuccessful
                          ? Colors.green
                          : Colors.red,
                    ),
                    title: Text(payment.studentName),
                    subtitle: Text(
                      '${currencyFormat.format(payment.amount)} - ${payment.paymentMethod}\n${DateFormat('MMM dd, yyyy').format(payment.paymentDate)}',
                    ),
                    trailing: Text(
                      payment.receiptNumber ?? payment.paymentReference,
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  );
                }).toList(),
              ),
            );
          }),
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