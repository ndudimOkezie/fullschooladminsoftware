import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:school_management_system/data/models/PayrollModel.dart';
import 'package:school_management_system/data/repositories/PayrollRepository.dart';

class PayrollController extends GetxController {
  final PayrollRepository _repository = PayrollRepository();

  // Observable lists
  var staff = <StaffMember>[].obs;
  var filteredStaff = <StaffMember>[].obs;
  var payrollRecords = <PayrollRecord>[].obs;
  var filteredPayrollRecords = <PayrollRecord>[].obs;
  var paymentHistory = <PaymentTransaction>[].obs;

  // Salary structures (cached)
  var salaryStructures = <String, SalaryStructure>{}.obs;

  // Loading states
  var isLoading = false.obs;
  var isLoadingPayroll = false.obs;
  var isProcessingPayment = false.obs;

  // Search and filters
  var searchQuery = ''.obs;
  var selectedDepartment = 'All'.obs;
  var selectedStatus = 'All'.obs;
  var selectedMonth = DateTime.now().month.obs;
  var selectedYear = DateTime.now().year.obs;

  // Stats
  var totalStaff = 0.obs;
  var activeStaff = 0.obs;
  var pendingPayments = 0.obs;
  var totalPendingAmount = 0.0.obs;
  var totalPaidThisMonth = 0.0.obs;

  // Selected items for bulk operations
  var selectedPayrollIds = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadStaff();
    loadPayrollRecords();
    loadPaymentHistory();
  }

  // ==================== STAFF OPERATIONS ====================

  Future<void> loadStaff() async {
    try {
      isLoading.value = true;
      staff.value = await _repository.getAllStaff();
      filteredStaff.value = staff;
      _calculateStaffStats();
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'Error',
        'Failed to load staff: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> addStaff(StaffMember staffMember) async {
    try {
      isLoading.value = true;
      bool success = await _repository.createStaff(staffMember);

      if (success) {
        staff.add(staffMember);
        applyStaffFilters();
        _calculateStaffStats();

        Get.back();
        Get.snackbar(
          'Success',
          'Staff member added successfully',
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
        'Failed to add staff member',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> updateStaff(String id, StaffMember updatedStaff) async {
    try {
      isLoading.value = true;
      bool success = await _repository.updateStaff(id, updatedStaff);

      if (success) {
        int index = staff.indexWhere((s) => s.id == id);
        if (index != -1) {
          staff[index] = updatedStaff;
          applyStaffFilters();
          _calculateStaffStats();
        }

        Get.back();
        Get.snackbar(
          'Success',
          'Staff member updated successfully',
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
        'Failed to update staff member',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> deleteStaff(String id) async {
    try {
      Get.defaultDialog(
        title: 'Confirm Delete',
        middleText: 'Are you sure you want to delete this staff member?',
        textConfirm: 'Delete',
        textCancel: 'Cancel',
        confirmTextColor: Colors.white,
        buttonColor: Colors.red,
        onConfirm: () async {
          Get.back();

          isLoading.value = true;
          bool success = await _repository.deleteStaff(id);

          if (success) {
            staff.removeWhere((s) => s.id == id);
            applyStaffFilters();
            _calculateStaffStats();

            Get.snackbar(
              'Success',
              'Staff member deleted successfully',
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
        'Failed to delete staff member',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // ==================== SALARY STRUCTURE OPERATIONS ====================

  Future<SalaryStructure?> getSalaryStructure(String staffId) async {
    try {
      if (salaryStructures.containsKey(staffId)) {
        return salaryStructures[staffId];
      }

      SalaryStructure? structure = await _repository.getSalaryStructure(staffId);
      if (structure != null) {
        salaryStructures[staffId] = structure;
      }
      return structure;
    } catch (e) {
      return null;
    }
  }

  Future<void> updateSalaryStructure(String staffId, SalaryStructure salary) async {
    try {
      bool success = await _repository.updateSalaryStructure(staffId, salary);

      if (success) {
        salaryStructures[staffId] = salary;

        Get.back();
        Get.snackbar(
          'Success',
          'Salary structure updated successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update salary structure',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // ==================== PAYROLL OPERATIONS ====================

  Future<void> loadPayrollRecords() async {
    try {
      isLoadingPayroll.value = true;
      payrollRecords.value = await _repository.getAllPayrollRecords();
      filteredPayrollRecords.value = payrollRecords;
      _calculatePayrollStats();
      isLoadingPayroll.value = false;
    } catch (e) {
      isLoadingPayroll.value = false;
      Get.snackbar(
        'Error',
        'Failed to load payroll records',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> generatePayroll(int year, int month) async {
    try {
      Get.defaultDialog(
        title: 'Generate Payroll',
        middleText: 'Generate payroll for ${_getMonthName(month)} $year?',
        textConfirm: 'Generate',
        textCancel: 'Cancel',
        confirmTextColor: Colors.white,
        onConfirm: () async {
          Get.back();

          isLoadingPayroll.value = true;
          bool success = await _repository.generatePayroll(year, month);

          if (success) {
            await loadPayrollRecords();

            Get.snackbar(
              'Success',
              'Payroll generated successfully for ${_getMonthName(month)} $year',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.green,
              colorText: Colors.white,
            );
          }

          isLoadingPayroll.value = false;
        },
      );
    } catch (e) {
      isLoadingPayroll.value = false;
      Get.snackbar(
        'Error',
        'Failed to generate payroll',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // ==================== PAYMENT OPERATIONS ====================

  Future<void> processSinglePayment(PayrollRecord record) async {
    TextEditingController paymentMethodController = TextEditingController();
    TextEditingController referenceController = TextEditingController();
    String selectedMethod = 'Bank Transfer';

    Get.defaultDialog(
      title: 'Process Payment',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Staff: ${record.staffName}'),
          SizedBox(height: 8),
          Text(
            'Amount: ₦${record.netSalary.toStringAsFixed(2)}',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: selectedMethod,
            decoration: InputDecoration(
              labelText: 'Payment Method',
              border: OutlineInputBorder(),
            ),
            items: ['Bank Transfer', 'Cash', 'Cheque']
                .map((method) => DropdownMenuItem(
              value: method,
              child: Text(method),
            ))
                .toList(),
            onChanged: (value) {
              selectedMethod = value!;
            },
          ),
          SizedBox(height: 12),
          TextField(
            controller: referenceController,
            decoration: InputDecoration(
              labelText: 'Payment Reference',
              hintText: 'e.g., TXN-123456',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      textConfirm: 'Process Payment',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      onConfirm: () async {
        if (referenceController.text.isEmpty) {
          Get.snackbar('Error', 'Please enter payment reference');
          return;
        }

        Get.back();

        isProcessingPayment.value = true;

        try {
          bool success = await _repository.processSalaryPayment(
            record.id!,
            selectedMethod,
            referenceController.text,
            'Admin User', // Replace with actual logged-in user
          );

          if (success) {
            // Update local record
            int index = payrollRecords.indexWhere((r) => r.id == record.id);
            if (index != -1) {
              payrollRecords[index] = record.copyWith(
                status: 'Paid',
                paidDate: DateTime.now(),
                paymentMethod: selectedMethod,
                paymentReference: referenceController.text,
              );
              applyPayrollFilters();
              _calculatePayrollStats();
            }

            Get.snackbar(
              'Success',
              'Payment processed successfully',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.green,
              colorText: Colors.white,
            );

            // Reload data
            await loadPayrollRecords();
            await loadPaymentHistory();
          }
        } catch (e) {
          Get.snackbar(
            'Error',
            'Failed to process payment: ${e.toString()}',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }

        isProcessingPayment.value = false;
      },
    );
  }

  Future<void> processBulkPayment() async {
    if (selectedPayrollIds.isEmpty) {
      Get.snackbar(
        'Error',
        'Please select at least one payment to process',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    String selectedMethod = 'Bank Transfer';

    Get.defaultDialog(
      title: 'Bulk Payment',
      middleText: 'Process ${selectedPayrollIds.length} payments via bulk transfer?',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Selected Payments: ${selectedPayrollIds.length}'),
          SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: selectedMethod,
            decoration: InputDecoration(
              labelText: 'Payment Method',
              border: OutlineInputBorder(),
            ),
            items: ['Bank Transfer', 'Bulk Transfer']
                .map((method) => DropdownMenuItem(
              value: method,
              child: Text(method),
            ))
                .toList(),
            onChanged: (value) {
              selectedMethod = value!;
            },
          ),
        ],
      ),
      textConfirm: 'Process',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      onConfirm: () async {
        Get.back();

        isProcessingPayment.value = true;

        try {
          bool success = await _repository.bulkPaymentProcessing(
            selectedPayrollIds,
            selectedMethod,
            'Admin User',
          );

          if (success) {
            selectedPayrollIds.clear();

            Get.snackbar(
              'Success',
              'Bulk payment processed successfully',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.green,
              colorText: Colors.white,
            );

            await loadPayrollRecords();
            await loadPaymentHistory();
          }
        } catch (e) {
          Get.snackbar(
            'Error',
            'Failed to process bulk payment',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }

        isProcessingPayment.value = false;
      },
    );
  }

  void togglePayrollSelection(String id) {
    if (selectedPayrollIds.contains(id)) {
      selectedPayrollIds.remove(id);
    } else {
      selectedPayrollIds.add(id);
    }
  }

  void selectAllPending() {
    selectedPayrollIds.clear();
    var pending = payrollRecords.where((r) => r.isPending).toList();
    selectedPayrollIds.addAll(pending.map((r) => r.id!).toList());
  }

  void clearSelection() {
    selectedPayrollIds.clear();
  }

  // ==================== PAYMENT HISTORY ====================

  Future<void> loadPaymentHistory() async {
    try {
      paymentHistory.value = await _repository.getPaymentHistory(null);
    } catch (e) {
      print('Error loading payment history: $e');
    }
  }

  // ==================== FILTERS ====================

  void searchStaff(String query) {
    searchQuery.value = query;
    applyStaffFilters();
  }

  void filterByDepartment(String department) {
    selectedDepartment.value = department;
    applyStaffFilters();
  }

  void filterByStatus(String status) {
    selectedStatus.value = status;
    applyStaffFilters();
  }

  void applyStaffFilters() {
    filteredStaff.value = staff.where((member) {
      bool matchesSearch = searchQuery.value.isEmpty ||
          member.fullName.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
          member.position.toLowerCase().contains(searchQuery.value.toLowerCase());

      bool matchesDepartment = selectedDepartment.value == 'All' ||
          member.department == selectedDepartment.value;

      bool matchesStatus = selectedStatus.value == 'All' ||
          member.status == selectedStatus.value;

      return matchesSearch && matchesDepartment && matchesStatus;
    }).toList();
  }

  void filterPayrollByMonth(int year, int month) {
    selectedYear.value = year;
    selectedMonth.value = month;
    applyPayrollFilters();
  }

  void applyPayrollFilters() {
    filteredPayrollRecords.value = payrollRecords.where((record) {
      return record.year == selectedYear.value &&
          record.monthNumber == selectedMonth.value;
    }).toList();
    _calculatePayrollStats();
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedDepartment.value = 'All';
    selectedStatus.value = 'All';
    filteredStaff.value = staff;
  }

  // ==================== STATISTICS ====================

  void _calculateStaffStats() {
    totalStaff.value = staff.length;
    activeStaff.value = staff.where((s) => s.status == 'Active').length;
  }

  void _calculatePayrollStats() {
    var pending = filteredPayrollRecords.where((r) => r.isPending).toList();
    pendingPayments.value = pending.length;
    totalPendingAmount.value = pending.fold(0, (sum, r) => sum + r.netSalary);

    var paid = filteredPayrollRecords.where((r) => r.isPaid).toList();
    totalPaidThisMonth.value = paid.fold(0, (sum, r) => sum + r.netSalary);
  }

  // ==================== HELPERS ====================

  String _getMonthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return months[month - 1];
  }

  List<StaffMember> getActiveStaff() {
    return staff.where((s) => s.status == 'Active').toList();
  }

  List<PayrollRecord> getPendingPayroll() {
    return payrollRecords.where((r) => r.isPending).toList();
  }
}