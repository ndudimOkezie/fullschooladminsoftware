import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:school_management_system/data/models/FeesModel.dart';
import 'package:school_management_system/data/repositories/FeesRepository.dart';



class FeesController extends GetxController {
  final FeesRepository _repository = FeesRepository();

  // Observable lists
  var students = <Student>[].obs;
  var feeRecords = <FeeRecord>[].obs;
  var filteredFeeRecords = <FeeRecord>[].obs;
  var feeStructures = <FeeStructure>[].obs;
  var paymentHistory = <FeePayment>[].obs;

  // Loading states
  var isLoading = false.obs;
  var isLoadingPayments = false.obs;
  var isProcessingPayment = false.obs;

  // Search and filters
  var searchQuery = ''.obs;
  var selectedClass = 'All'.obs;
  var selectedStatus = 'All'.obs;
  var selectedTerm = 'First Term'.obs;
  var selectedSession = '2024/2025'.obs;

  // Stats
  var totalStudents = 0.obs;
  var totalFeeAmount = 0.0.obs;
  var totalCollected = 0.0.obs;
  var totalOutstanding = 0.0.obs;
  var paidCount = 0.obs;
  var partiallyPaidCount = 0.obs;
  var unpaidCount = 0.obs;
  var overdueCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    loadStudents();
    loadFeeRecords();
    loadFeeStructures();
    loadPaymentHistory();
    loadStatistics();
  }

  // ==================== STUDENT OPERATIONS ====================

  Future<void> loadStudents() async {
    try {
      students.value = await _repository.getAllStudents();
    } catch (e) {
      print('Error loading students: $e');
    }
  }

  // ==================== FEE STRUCTURE OPERATIONS ====================

  Future<void> loadFeeStructures() async {
    try {
      feeStructures.value = await _repository.getAllFeeStructures();
    } catch (e) {
      print('Error loading fee structures: $e');
    }
  }

  Future<FeeStructure?> getFeeStructureForClass(String classLevel) async {
    try {
      return await _repository.getFeeStructure(
        classLevel,
        selectedTerm.value,
      );
    } catch (e) {
      return null;
    }
  }

  // ==================== FEE RECORD OPERATIONS ====================

  Future<void> loadFeeRecords() async {
    try {
      isLoading.value = true;
      feeRecords.value = await _repository.getAllFeeRecords();
      filteredFeeRecords.value = feeRecords;
      _calculateStats();
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'Error',
        'Failed to load fee records',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> generateFeeRecords() async {
    try {
      Get.defaultDialog(
        title: 'Generate Fee Records',
        middleText:
        'Generate fee records for ${selectedTerm.value} ${selectedSession.value}?\n\nThis will create fee records for all active students.',
        textConfirm: 'Generate',
        textCancel: 'Cancel',
        confirmTextColor: Colors.white,
        onConfirm: () async {
          Get.back();

          isLoading.value = true;
          bool success = await _repository.generateFeeRecords(
            selectedTerm.value,
            selectedSession.value,
          );

          if (success) {
            await loadFeeRecords();

            Get.snackbar(
              'Success',
              'Fee records generated successfully',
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
        'Failed to generate fee records',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // ==================== PAYMENT OPERATIONS ====================

  Future<void> processPayment({
    required FeeRecord feeRecord,
    required double amount,
    required String paymentMethod,
    required String paidBy,
    bool isPartial = false,
  }) async {
    try {
      isProcessingPayment.value = true;

      // Validate amount
      if (amount <= 0) {
        Get.snackbar('Error', 'Invalid payment amount');
        isProcessingPayment.value = false;
        return;
      }

      if (amount > feeRecord.balance) {
        Get.snackbar('Error', 'Amount exceeds outstanding balance');
        isProcessingPayment.value = false;
        return;
      }

      // For online payment methods (Card, Bank Transfer)
      if (paymentMethod == 'Card' || paymentMethod == 'Bank Transfer') {
        // Initiate payment with gateway (Paystack/Flutterwave)
        var response = await _repository.initiatePayment(
          feeRecordId: feeRecord.id!,
          studentId: feeRecord.studentId,
          amount: amount,
          paymentMethod: paymentMethod,
          paidBy: paidBy,
        );

        if (response['success']) {
          // In real app, redirect to payment gateway
          String paymentUrl = response['data']['authorization_url'];
          String reference = response['data']['reference'];

          Get.snackbar(
            'Payment Initiated',
            'Redirecting to payment gateway...',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.blue,
            colorText: Colors.white,
          );

          // Simulate payment gateway redirect (in real app, use webview or browser)
          await Future.delayed(Duration(seconds: 2));

          // Simulate successful payment
          bool confirmed = await _repository.confirmPayment(
            feeRecordId: feeRecord.id!,
            paymentReference: reference,
            amount: amount,
          );

          if (confirmed) {
            _handleSuccessfulPayment(feeRecord, amount);
          }
        }
      } else {
        // For Cash/Manual payments
        String reference = 'CASH-${DateTime.now().millisecondsSinceEpoch}';

        bool success = await _repository.recordManualPayment(
          feeRecordId: feeRecord.id!,
          studentId: feeRecord.studentId,
          amount: amount,
          paymentMethod: paymentMethod,
          paidBy: paidBy,
          reference: reference,
        );

        if (success) {
          _handleSuccessfulPayment(feeRecord, amount);
        }
      }

      isProcessingPayment.value = false;
    } catch (e) {
      isProcessingPayment.value = false;
      Get.snackbar(
        'Error',
        'Payment failed: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void _handleSuccessfulPayment(FeeRecord feeRecord, double amount) {
    // Update local record
    int index = feeRecords.indexWhere((r) => r.id == feeRecord.id);
    if (index != -1) {
      feeRecords[index] = feeRecord.copyWith(
        amountPaid: feeRecord.amountPaid + amount,
        lastPaymentDate: DateTime.now(),
      );
      applyFilters();
      _calculateStats();
    }

    Get.back();
    Get.snackbar(
      'Success',
      'Payment of ₦${amount.toStringAsFixed(2)} received successfully!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );

    // Show receipt dialog
    _showReceiptDialog(feeRecord, amount);

    // Reload data
    loadFeeRecords();
    loadPaymentHistory();
  }

  void _showReceiptDialog(FeeRecord feeRecord, double amount) {
    String receiptNumber = 'RCP-${DateTime.now().millisecondsSinceEpoch}';

    Get.dialog(
      AlertDialog(
        title: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 32),
            SizedBox(width: 12),
            Text('Payment Receipt'),
          ],
        ),
        content: Container(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _receiptRow('Receipt No:', receiptNumber),
              _receiptRow('Student:', feeRecord.studentName),
              _receiptRow('Admission No:', feeRecord.admissionNumber),
              _receiptRow('Class:', feeRecord.classLevel),
              _receiptRow('Term:', feeRecord.term),
              Divider(thickness: 2),
              _receiptRow('Amount Paid:', '₦${amount.toStringAsFixed(2)}',
                  bold: true),
              _receiptRow('Previous Balance:',
                  '₦${feeRecord.balance.toStringAsFixed(2)}'),
              _receiptRow('New Balance:',
                  '₦${(feeRecord.balance - amount).toStringAsFixed(2)}',
                  bold: true),
              Divider(thickness: 2),
              _receiptRow('Payment Date:',
                  DateTime.now().toString().split(' ')[0]),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Get.snackbar('Download', 'Receipt downloaded (Feature coming soon)');
            },
            icon: Icon(Icons.download),
            label: Text('Download PDF'),
          ),
        ],
      ),
    );
  }

  Widget _receiptRow(String label, String value, {bool bold = false}) {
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

  void showPaymentDialog(FeeRecord feeRecord) {
    TextEditingController amountController = TextEditingController();
    TextEditingController paidByController = TextEditingController();
    String selectedMethod = 'Bank Transfer';
    bool isPartialPayment = false;

    // Pre-fill with remaining balance
    amountController.text = feeRecord.balance.toString();

    Get.dialog(
      AlertDialog(
        title: Text('Process Payment'),
        content: SingleChildScrollView(
          child: Container(
            width: 450,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Student Info
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Student: ${feeRecord.studentName}',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('Class: ${feeRecord.classLevel}'),
                      Text('Total Fee: ₦${feeRecord.totalFeeAmount.toStringAsFixed(0)}'),
                      Text('Paid: ₦${feeRecord.amountPaid.toStringAsFixed(0)}'),
                      Text(
                        'Balance: ₦${feeRecord.balance.toStringAsFixed(0)}',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.red),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16),

                // Amount
                TextField(
                  controller: amountController,
                  decoration: InputDecoration(
                    labelText: 'Amount to Pay',
                    prefixText: '₦ ',
                    border: OutlineInputBorder(),
                    hintText: feeRecord.balance.toString(),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    double? amount = double.tryParse(value);
                    if (amount != null) {
                      isPartialPayment = amount < feeRecord.balance;
                    }
                  },
                ),
                SizedBox(height: 12),

                // Payment Method
                DropdownButtonFormField<String>(
                  value: selectedMethod,
                  decoration: InputDecoration(
                    labelText: 'Payment Method',
                    border: OutlineInputBorder(),
                  ),
                  items: ['Bank Transfer', 'Card', 'Cash', 'USSD']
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

                // Paid By
                TextField(
                  controller: paidByController,
                  decoration: InputDecoration(
                    labelText: 'Paid By (Parent/Guardian Name)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              double? amount = double.tryParse(amountController.text);
              String paidBy = paidByController.text.trim();

              if (amount == null || amount <= 0) {
                Get.snackbar('Error', 'Please enter a valid amount');
                return;
              }

              if (paidBy.isEmpty) {
                Get.snackbar('Error', 'Please enter payer name');
                return;
              }

              processPayment(
                feeRecord: feeRecord,
                amount: amount,
                paymentMethod: selectedMethod,
                paidBy: paidBy,
                isPartial: amount < feeRecord.balance,
              );
            },
            child: Text('Process Payment'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== PAYMENT HISTORY ====================

  Future<void> loadPaymentHistory() async {
    try {
      isLoadingPayments.value = true;
      paymentHistory.value = await _repository.getPaymentHistory(null);
      isLoadingPayments.value = false;
    } catch (e) {
      isLoadingPayments.value = false;
    }
  }

  // ==================== FILTERS ====================

  void searchFeeRecords(String query) {
    searchQuery.value = query;
    applyFilters();
  }

  void filterByClass(String classLevel) {
    selectedClass.value = classLevel;
    applyFilters();
  }

  void filterByStatus(String status) {
    selectedStatus.value = status;
    applyFilters();
  }

  void applyFilters() {
    filteredFeeRecords.value = feeRecords.where((record) {
      bool matchesSearch = searchQuery.value.isEmpty ||
          record.studentName
              .toLowerCase()
              .contains(searchQuery.value.toLowerCase()) ||
          record.admissionNumber
              .toLowerCase()
              .contains(searchQuery.value.toLowerCase());

      bool matchesClass = selectedClass.value == 'All' ||
          record.classLevel == selectedClass.value;

      bool matchesStatus = selectedStatus.value == 'All' ||
          record.status == selectedStatus.value;

      return matchesSearch && matchesClass && matchesStatus;
    }).toList();
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedClass.value = 'All';
    selectedStatus.value = 'All';
    filteredFeeRecords.value = feeRecords;
  }

  // ==================== STATISTICS ====================

  Future<void> loadStatistics() async {
    try {
      var stats = await _repository.getPaymentStatistics();
      totalStudents.value = stats['totalStudents'] ?? 0;
      totalFeeAmount.value = (stats['totalFeeAmount'] ?? 0).toDouble();
      totalCollected.value = (stats['totalCollected'] ?? 0).toDouble();
      totalOutstanding.value = (stats['totalOutstanding'] ?? 0).toDouble();
      paidCount.value = stats['paidStudents'] ?? 0;
      partiallyPaidCount.value = stats['partiallyPaidStudents'] ?? 0;
      unpaidCount.value = stats['unpaidStudents'] ?? 0;
    } catch (e) {
      _calculateStats();
    }
  }

  void _calculateStats() {
    totalStudents.value = feeRecords.length;
    totalFeeAmount.value =
        feeRecords.fold(0, (sum, record) => sum + record.totalFeeAmount);
    totalCollected.value =
        feeRecords.fold(0, (sum, record) => sum + record.amountPaid);
    totalOutstanding.value =
        feeRecords.fold(0, (sum, record) => sum + record.balance);
    paidCount.value = feeRecords.where((r) => r.isPaid).length;
    partiallyPaidCount.value = feeRecords.where((r) => r.isPartiallyPaid).length;
    unpaidCount.value = feeRecords.where((r) => r.isUnpaid).length;
    overdueCount.value = feeRecords.where((r) => r.isOverdue).length;
  }

  // ==================== HELPERS ====================

  List<FeeRecord> getPaidRecords() {
    return feeRecords.where((r) => r.isPaid).toList();
  }

  List<FeeRecord> getUnpaidRecords() {
    return feeRecords.where((r) => r.isUnpaid || r.isOverdue).toList();
  }

  List<FeeRecord> getOverdueRecords() {
    return feeRecords.where((r) => r.isOverdue).toList();
  }
}