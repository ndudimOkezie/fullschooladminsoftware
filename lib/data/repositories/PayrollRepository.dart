import 'package:flutter/material.dart';
import 'package:school_management_system/data/models/PayrollModel.dart';
import '../providers/api_provider.dart';


class PayrollRepository {
  final ApiProvider _apiProvider = ApiProvider();

  // ==================== STAFF OPERATIONS ====================

  Future<List<StaffMember>> getAllStaff() async {
    try {
      final response = await _apiProvider.get('/payroll/staff');
      if (response['success']) {
        List<dynamic> data = response['data'];
        return data.map((staff) => StaffMember.fromJson(staff)).toList();
      }
      throw Exception('Failed to load staff');
    } catch (e) {
      return _getMockStaff();
    }
  }

  Future<StaffMember?> getStaffById(String id) async {
    try {
      final response = await _apiProvider.get('/payroll/staff/$id');
      if (response['success']) {
        return StaffMember.fromJson(response['data']);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to load staff');
    }
  }

  Future<bool> createStaff(StaffMember staff) async {
    try {
      final response = await _apiProvider.post(
        '/payroll/staff',
        data: staff.toJson(),
      );
      return response['success'] ?? false;
    } catch (e) {
      throw Exception('Failed to create staff');
    }
  }

  Future<bool> updateStaff(String id, StaffMember staff) async {
    try {
      final response = await _apiProvider.put(
        '/payroll/staff/$id',
        data: staff.toJson(),
      );
      return response['success'] ?? false;
    } catch (e) {
      throw Exception('Failed to update staff');
    }
  }

  Future<bool> deleteStaff(String id) async {
    try {
      final response = await _apiProvider.delete('/payroll/staff/$id');
      return response['success'] ?? false;
    } catch (e) {
      throw Exception('Failed to delete staff');
    }
  }

  // ==================== SALARY STRUCTURE OPERATIONS ====================

  Future<SalaryStructure?> getSalaryStructure(String staffId) async {
    try {
      final response = await _apiProvider.get('/payroll/salary/$staffId');
      if (response['success']) {
        return SalaryStructure.fromJson(response['data']);
      }
      return null;
    } catch (e) {
      return _getMockSalaryStructure(staffId);
    }
  }

  Future<bool> createSalaryStructure(SalaryStructure salary) async {
    try {
      final response = await _apiProvider.post(
        '/payroll/salary',
        data: salary.toJson(),
      );
      return response['success'] ?? false;
    } catch (e) {
      throw Exception('Failed to create salary structure');
    }
  }

  Future<bool> updateSalaryStructure(String id, SalaryStructure salary) async {
    try {
      final response = await _apiProvider.put(
        '/payroll/salary/$id',
        data: salary.toJson(),
      );
      return response['success'] ?? false;
    } catch (e) {
      throw Exception('Failed to update salary structure');
    }
  }

  // ==================== PAYROLL OPERATIONS ====================

  Future<List<PayrollRecord>> getAllPayrollRecords() async {
    try {
      final response = await _apiProvider.get('/payroll/records');
      if (response['success']) {
        List<dynamic> data = response['data'];
        return data.map((record) => PayrollRecord.fromJson(record)).toList();
      }
      throw Exception('Failed to load payroll records');
    } catch (e) {
      return _getMockPayrollRecords();
    }
  }

  Future<List<PayrollRecord>> getPayrollByMonth(int year, int month) async {
    try {
      final response = await _apiProvider.get(
        '/payroll/records?year=$year&month=$month',
      );
      if (response['success']) {
        List<dynamic> data = response['data'];
        return data.map((record) => PayrollRecord.fromJson(record)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<List<PayrollRecord>> getPendingPayroll() async {
    try {
      final response = await _apiProvider.get('/payroll/records?status=pending');
      if (response['success']) {
        List<dynamic> data = response['data'];
        return data.map((record) => PayrollRecord.fromJson(record)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<bool> generatePayroll(int year, int month) async {
    try {
      final response = await _apiProvider.post(
        '/payroll/generate',
        data: {'year': year, 'month': month},
      );
      return response['success'] ?? false;
    } catch (e) {
      throw Exception('Failed to generate payroll');
    }
  }

  // ==================== PAYMENT OPERATIONS ====================

  Future<bool> processSalaryPayment(
      String payrollRecordId,
      String paymentMethod,
      String paymentReference,
      String initiatedBy,
      ) async {
    try {
      final response = await _apiProvider.post(
        '/payroll/process-payment',
        data: {
          'payrollRecordId': payrollRecordId,
          'paymentMethod': paymentMethod,
          'paymentReference': paymentReference,
          'initiatedBy': initiatedBy,
        },
      );
      return response['success'] ?? false;
    } catch (e) {
      throw Exception('Failed to process payment');
    }
  }

  Future<bool> bulkPaymentProcessing(
      List<String> payrollRecordIds,
      String paymentMethod,
      String initiatedBy,
      ) async {
    try {
      final response = await _apiProvider.post(
        '/payroll/bulk-payment',
        data: {
          'payrollRecordIds': payrollRecordIds,
          'paymentMethod': paymentMethod,
          'initiatedBy': initiatedBy,
        },
      );
      return response['success'] ?? false;
    } catch (e) {
      throw Exception('Failed to process bulk payment');
    }
  }

  Future<List<PaymentTransaction>> getPaymentHistory(String? staffId) async {
    try {
      String endpoint = '/payroll/payments';
      if (staffId != null) {
        endpoint += '?staffId=$staffId';
      }
      final response = await _apiProvider.get(endpoint);
      if (response['success']) {
        List<dynamic> data = response['data'];
        return data.map((txn) => PaymentTransaction.fromJson(txn)).toList();
      }
      return [];
    } catch (e) {
      return _getMockPaymentHistory();
    }
  }

  // ==================== MOCK DATA ====================

  List<StaffMember> _getMockStaff() {
    return [
      StaffMember(
        id: '1',
        firstName: 'Faith',
        lastName: 'Eze',
        email: 'Eze.Faith@school.com',
        phone: '08012345678',
        position: 'Principal',
        department: 'Administration',
        dateHired: DateTime(2020, 1, 15),
        employmentType: 'Full-time',
        status: 'Active',
        bankName: 'GTBank',
        accountNumber: '0123456789',
        accountName: 'Faith Eze',
      ),
      StaffMember(
        id: '2',
        firstName: 'Uche',
        lastName: 'Abba',
        email: 'Uche.Abba@school.com',
        phone: '08098765432',
        position: 'Mathematics Teacher',
        department: 'Teaching Staff',
        dateHired: DateTime(2021, 9, 1),
        employmentType: 'Full-time',
        status: 'Active',
        bankName: 'Access Bank',
        accountNumber: '9876543210',
        accountName: 'Uche Abba',
      ),
      StaffMember(
        id: '3',
        firstName: 'David',
        lastName: 'Eze',
        email: 'david.eze@school.com',
        phone: '08055551234',
        position: 'English Teacher',
        department: 'Teaching Staff',
        dateHired: DateTime(2019, 3, 10),
        employmentType: 'Full-time',
        status: 'Active',
        bankName: 'First Bank',
        accountNumber: '2222333344',
        accountName: 'David Eze',
      ),
      StaffMember(
        id: '4',
        firstName: 'Grace',
        lastName: 'Abba',
        email: 'grace.Abba@school.com',
        phone: '08077778888',
        position: 'Bursar',
        department: 'Finance',
        dateHired: DateTime(2018, 6, 20),
        employmentType: 'Full-time',
        status: 'Active',
        bankName: 'Zenith Bank',
        accountNumber: '5555666677',
        accountName: 'Grace Abba',
      ),
      StaffMember(
        id: '5',
        firstName: 'Emeke',
        lastName: 'kanu',
        email: 'emeke.kanu@school.com',
        phone: '08099990000',
        position: 'Security Guard',
        department: 'Support Staff',
        dateHired: DateTime(2022, 1, 5),
        employmentType: 'Part-time',
        status: 'Active',
        bankName: 'UBA',
        accountNumber: '8888999900',
        accountName: 'Emaka Kanu',
      ),
    ];
  }

  SalaryStructure _getMockSalaryStructure(String staffId) {
    Map<String, Map<String, double>> salaries = {
      '1': {
        'basic': 500000,
        'housing': 200000,
        'transport': 100000,
        'medical': 50000,
        'tax': 75000,
        'pension': 40000,
      },
      '2': {
        'basic': 180000,
        'housing': 60000,
        'transport': 40000,
        'medical': 20000,
        'tax': 27000,
        'pension': 14400,
      },
      '3': {
        'basic': 180000,
        'housing': 60000,
        'transport': 40000,
        'medical': 20000,
        'tax': 27000,
        'pension': 14400,
      },
      '4': {
        'basic': 250000,
        'housing': 100000,
        'transport': 50000,
        'medical': 30000,
        'tax': 43000,
        'pension': 20000,
      },
      '5': {
        'basic': 60000,
        'housing': 20000,
        'transport': 10000,
        'medical': 5000,
        'tax': 9500,
        'pension': 4800,
      },
    };

    var salary = salaries[staffId] ?? salaries['2']!;

    return SalaryStructure(
      id: staffId,
      staffId: staffId,
      basicSalary: salary['basic']!,
      housingAllowance: salary['housing']!,
      transportAllowance: salary['transport']!,
      medicalAllowance: salary['medical']!,
      taxDeduction: salary['tax']!,
      pensionDeduction: salary['pension']!,
      effectiveDate: DateTime(2025, 1, 1),
    );
  }

  List<PayrollRecord> _getMockPayrollRecords() {
    return [
      PayrollRecord(
        id: '1',
        staffId: '1',
        staffName: 'Faith Eze',
        month: 'December 2024',
        year: 2024,
        monthNumber: 12,
        grossSalary: 850000,
        totalDeductions: 115000,
        netSalary: 735000,
        status: 'Paid',
        generatedDate: DateTime(2024, 12, 25),
        paidDate: DateTime(2024, 12, 28),
        paymentMethod: 'Bank Transfer',
        paymentReference: 'TXN-2024-12-001',
      ),
      PayrollRecord(
        id: '2',
        staffId: '2',
        staffName: 'Uche Abba',
        month: 'December 2024',
        year: 2024,
        monthNumber: 12,
        grossSalary: 300000,
        totalDeductions: 41400,
        netSalary: 258600,
        status: 'Pending',
        generatedDate: DateTime(2024, 12, 25),
      ),
      PayrollRecord(
        id: '3',
        staffId: '3',
        staffName: 'David Eze',
        month: 'December 2024',
        year: 2024,
        monthNumber: 12,
        grossSalary: 300000,
        totalDeductions: 41400,
        netSalary: 258600,
        status: 'Pending',
        generatedDate: DateTime(2024, 12, 25),
      ),
      PayrollRecord(
        id: '4',
        staffId: '4',
        staffName: 'Grace Abba',
        month: 'December 2024',
        year: 2024,
        monthNumber: 12,
        grossSalary: 430000,
        totalDeductions: 63000,
        netSalary: 367000,
        status: 'Pending',
        generatedDate: DateTime(2024, 12, 25),
      ),
    ];
  }

  List<PaymentTransaction> _getMockPaymentHistory() {
    return [
      PaymentTransaction(
        id: '1',
        payrollRecordId: '1',
        staffId: '1',
        staffName: 'Emeke Kanu',
        amount: 735000,
        paymentMethod: 'Bank Transfer',
        paymentReference: 'TXN-2024-12-001',
        paymentDate: DateTime(2024, 12, 28),
        initiatedBy: 'Admin User',
        status: 'Success',
      ),
    ];
  }
}