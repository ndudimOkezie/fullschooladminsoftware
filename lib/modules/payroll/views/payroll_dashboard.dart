import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:school_management_system/app/routes/app_routes.dart';
import 'package:school_management_system/modules/auth/controllers/auth_controller.dart';
import 'package:school_management_system/modules/payroll/controllers/PayrollController.dart';



class PayrollDashboard extends StatelessWidget {
  final PayrollController controller = Get.put(PayrollController());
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
                    if (controller.isLoading.value && controller.staff.isEmpty) {
                      return Center(child: CircularProgressIndicator());
                    }

                    return RefreshIndicator(
                      onRefresh: () async {
                        await controller.loadStaff();
                        await controller.loadPayrollRecords();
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
                            _buildActionButtons(),
                            SizedBox(height: 30),
                            _buildPendingPaymentsSection(),
                            SizedBox(height: 30),
                            _buildStaffListSection(),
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
                _buildSidebarItem('Inventory', Icons.inventory, AppRoutes.INVENTORY_DASHBOARD),
                _buildSidebarItem('Payroll', Icons.account_balance_wallet, AppRoutes.PAYROLL_DASHBOARD, isActive: true),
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
            'Payroll Management',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          Row(
            children: [
              Obx(() {
                int pending = controller.pendingPayments.value;
                return Stack(
                  children: [
                    IconButton(
                      icon: Icon(Icons.notifications),
                      onPressed: () => _showPendingPaymentsDialog(),
                    ),
                    if (pending > 0)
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
                            '$pending',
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
              'Payroll Overview',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Manage staff salaries and payments',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
            ),
          ],
        ),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: () => _showGeneratePayrollDialog(),
              icon: Icon(Icons.add_circle),
              label: Text('Generate Payroll'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              ),
            ),
            SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: () => _showAddStaffDialog(),
              icon: Icon(Icons.person_add),
              label: Text('Add Staff'),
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
          'Total Staff',
          '${controller.totalStaff.value}',
          Icons.people,
          Colors.blue,
          subtitle: '${controller.activeStaff.value} active',
        ),
        _buildStatCard(
          'Pending Payments',
          '${controller.pendingPayments.value}',
          Icons.pending,
          Colors.orange,
          subtitle: currencyFormat.format(controller.totalPendingAmount.value),
        ),
        _buildStatCard(
          'Paid This Month',
          currencyFormat.format(controller.totalPaidThisMonth.value),
          Icons.check_circle,
          Colors.green,
          subtitle: 'Total disbursed',
        ),
        _buildStatCard(
          'Active Payrolls',
          '${controller.payrollRecords.length}',
          Icons.receipt,
          Colors.purple,
          subtitle: 'All records',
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

  Widget _buildActionButtons() {
    return Wrap(
      spacing: 12,
      children: [
        ElevatedButton.icon(
          onPressed: () => Get.toNamed(AppRoutes.PAYROLL_STAFF_LIST),
          icon: Icon(Icons.list),
          label: Text('Staff List'),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
        ),
        ElevatedButton.icon(
          onPressed: () => _showPaymentHistoryDialog(),
          icon: Icon(Icons.history),
          label: Text('Payment History'),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
        ),
        Obx(() => ElevatedButton.icon(
          onPressed: controller.selectedPayrollIds.isEmpty
              ? null
              : () => controller.processBulkPayment(),
          icon: Icon(Icons.payment),
          label: Text('Bulk Payment (${controller.selectedPayrollIds.length})'),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
        )),
      ],
    );
  }

  Widget _buildPendingPaymentsSection() {
    return Obx(() {
      var pending = controller.getPendingPayroll();

      if (pending.isEmpty) {
        return Card(
          child: Padding(
            padding: EdgeInsets.all(40),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.check_circle, size: 60, color: Colors.green),
                  SizedBox(height: 16),
                  Text(
                    'No pending payments',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text('All salaries have been paid'),
                ],
              ),
            ),
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Pending Payments (${pending.length})',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: () => controller.selectAllPending(),
                    icon: Icon(Icons.select_all),
                    label: Text('Select All'),
                  ),
                  TextButton.icon(
                    onPressed: () => controller.clearSelection(),
                    icon: Icon(Icons.clear),
                    label: Text('Clear'),
                  ),
                ],
              ),
            ],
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
                    DataColumn(label: Text('Select')),
                    DataColumn(label: Text('Staff Name')),
                    DataColumn(label: Text('Position')),
                    DataColumn(label: Text('Month')),
                    DataColumn(label: Text('Gross Salary')),
                    DataColumn(label: Text('Deductions')),
                    DataColumn(label: Text('Net Salary')),
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: pending.map((record) {
                    var staff = controller.staff.firstWhere(
                          (s) => s.id == record.staffId,
                      orElse: () => controller.staff.first,
                    );

                    return DataRow(
                      selected: controller.selectedPayrollIds.contains(record.id),
                      cells: [
                        DataCell(
                          Checkbox(
                            value: controller.selectedPayrollIds.contains(record.id),
                            onChanged: (value) => controller.togglePayrollSelection(record.id!),
                          ),
                        ),
                        DataCell(Text(record.staffName)),
                        DataCell(Text(staff.position)),
                        DataCell(Text(record.month)),
                        DataCell(Text(currencyFormat.format(record.grossSalary))),
                        DataCell(Text(currencyFormat.format(record.totalDeductions))),
                        DataCell(
                          Text(
                            currencyFormat.format(record.netSalary),
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        DataCell(
                          ElevatedButton.icon(
                            onPressed: () => controller.processSinglePayment(record),
                            icon: Icon(Icons.payment, size: 16),
                            label: Text('Pay'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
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

  Widget _buildStaffListSection() {
    return Obx(() {
      if (controller.staff.isEmpty) {
        return Card(
          child: Padding(
            padding: EdgeInsets.all(40),
            child: Center(
              child: Text('No staff members found'),
            ),
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Staff Members (${controller.staff.length})',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: () => Get.toNamed(AppRoutes.PAYROLL_STAFF_LIST),
                icon: Icon(Icons.visibility),
                label: Text('View All'),
              ),
            ],
          ),
          SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: controller.staff.take(6).map((staff) {
              return _buildStaffCard(staff);
            }).toList(),
          ),
        ],
      );
    });
  }

  Widget _buildStaffCard(staff) {
    return Container(
      width: 280,
      padding: EdgeInsets.all(16),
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
            children: [
              CircleAvatar(
                child: Text(staff.firstName[0]),
                backgroundColor: Colors.blue,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      staff.fullName,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      staff.position,
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text('Department: ${staff.department}', style: TextStyle(fontSize: 12)),
          Text('Status: ${staff.status}', style: TextStyle(fontSize: 12)),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _viewSalaryStructure(staff),
                  child: Text('Salary', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
              SizedBox(width: 8),
              IconButton(
                onPressed: () => _editStaff(staff),
                icon: Icon(Icons.edit, size: 18),
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showGeneratePayrollDialog() {
    Get.dialog(
      AlertDialog(
        title: Text('Generate Payroll'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Generate payroll for December 2024?'),
            SizedBox(height: 16),
            Text(
              'This will create payroll records for all active staff members.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.generatePayroll(2024, 12);
            },
            child: Text('Generate'),
          ),
        ],
      ),
    );
  }

  void _showAddStaffDialog() {
    Get.snackbar('Add Staff', 'Navigate to full staff management page (Coming soon)');
  }

  void _showPendingPaymentsDialog() {
    // Scroll to pending payments section
    Get.snackbar('Pending Payments', 'See pending payments below');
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
                children: controller.paymentHistory.map((txn) {
                  return ListTile(
                    leading: Icon(Icons.check_circle, color: Colors.green),
                    title: Text(txn.staffName),
                    subtitle: Text(
                      '${currencyFormat.format(txn.amount)} - ${txn.paymentMethod}\n${DateFormat('MMM dd, yyyy').format(txn.paymentDate)}',
                    ),
                    trailing: Text(
                      txn.paymentReference,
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

  void _viewSalaryStructure(staff) {
    Get.snackbar('Salary Structure', 'View salary for ${staff.fullName} (Coming soon)');
  }

  void _editStaff(staff) {
    Get.snackbar('Edit Staff', 'Edit ${staff.fullName} (Coming soon)');
  }
}