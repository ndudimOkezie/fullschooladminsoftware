import 'package:flutter/material.dart';
import 'package:school_management_system/data/models/FeesModel.dart';
import 'package:school_management_system/data/providers/api_provider.dart';


class FeesRepository {
  final ApiProvider _apiProvider = ApiProvider();

  // ==================== STUDENT OPERATIONS ====================

  Future<List<Student>> getAllStudents() async {
    try {
      final response = await _apiProvider.get('/fees/students');
      if (response['success']) {
        List<dynamic> data = response['data'];
        return data.map((student) => Student.fromJson(student)).toList();
      }
      throw Exception('Failed to load students');
    } catch (e) {
      return _getMockStudents();
    }
  }

  Future<Student?> getStudentById(String id) async {
    try {
      final response = await _apiProvider.get('/fees/students/$id');
      if (response['success']) {
        return Student.fromJson(response['data']);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to load student');
    }
  }

  // ==================== FEE STRUCTURE OPERATIONS ====================

  Future<List<FeeStructure>> getAllFeeStructures() async {
    try {
      final response = await _apiProvider.get('/fees/structures');
      if (response['success']) {
        List<dynamic> data = response['data'];
        return data.map((fee) => FeeStructure.fromJson(fee)).toList();
      }
      throw Exception('Failed to load fee structures');
    } catch (e) {
      return _getMockFeeStructures();
    }
  }

  Future<FeeStructure?> getFeeStructure(String classLevel, String term) async {
    try {
      final response = await _apiProvider.get(
        '/fees/structures?class=$classLevel&term=$term',
      );
      if (response['success']) {
        return FeeStructure.fromJson(response['data']);
      }
      return null;
    } catch (e) {
      return _getMockFeeStructure(classLevel, term);
    }
  }

  Future<bool> createFeeStructure(FeeStructure structure) async {
    try {
      final response = await _apiProvider.post(
        '/fees/structures',
        data: structure.toJson(),
      );
      return response['success'] ?? false;
    } catch (e) {
      throw Exception('Failed to create fee structure');
    }
  }

  // ==================== FEE RECORD OPERATIONS ====================

  Future<List<FeeRecord>> getAllFeeRecords() async {
    try {
      final response = await _apiProvider.get('/fees/records');
      if (response['success']) {
        List<dynamic> data = response['data'];
        return data.map((record) => FeeRecord.fromJson(record)).toList();
      }
      throw Exception('Failed to load fee records');
    } catch (e) {
      return _getMockFeeRecords();
    }
  }

  Future<FeeRecord?> getFeeRecordByStudent(String studentId) async {
    try {
      final response = await _apiProvider.get('/fees/records/student/$studentId');
      if (response['success']) {
        return FeeRecord.fromJson(response['data']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<List<FeeRecord>> getUnpaidFeeRecords() async {
    try {
      final response = await _apiProvider.get('/fees/records?status=unpaid');
      if (response['success']) {
        List<dynamic> data = response['data'];
        return data.map((record) => FeeRecord.fromJson(record)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<bool> generateFeeRecords(String term, String session) async {
    try {
      final response = await _apiProvider.post(
        '/fees/generate',
        data: {'term': term, 'session': session},
      );
      return response['success'] ?? false;
    } catch (e) {
      throw Exception('Failed to generate fee records');
    }
  }

  // ==================== PAYMENT OPERATIONS ====================

  Future<Map<String, dynamic>> initiatePayment({
    required String feeRecordId,
    required String studentId,
    required double amount,
    required String paymentMethod,
    required String paidBy,
  }) async {
    try {
      final response = await _apiProvider.post(
        '/fees/payments/initiate',
        data: {
          'feeRecordId': feeRecordId,
          'studentId': studentId,
          'amount': amount,
          'paymentMethod': paymentMethod,
          'paidBy': paidBy,
        },
      );
      return response;
    } catch (e) {
      throw Exception('Failed to initiate payment');
    }
  }

  Future<bool> confirmPayment({
    required String feeRecordId,
    required String paymentReference,
    required double amount,
  }) async {
    try {
      final response = await _apiProvider.post(
        '/fees/payments/confirm',
        data: {
          'feeRecordId': feeRecordId,
          'paymentReference': paymentReference,
          'amount': amount,
        },
      );
      return response['success'] ?? false;
    } catch (e) {
      throw Exception('Failed to confirm payment');
    }
  }

  Future<bool> recordManualPayment({
    required String feeRecordId,
    required String studentId,
    required double amount,
    required String paymentMethod,
    required String paidBy,
    required String reference,
  }) async {
    try {
      final response = await _apiProvider.post(
        '/fees/payments/manual',
        data: {
          'feeRecordId': feeRecordId,
          'studentId': studentId,
          'amount': amount,
          'paymentMethod': paymentMethod,
          'paidBy': paidBy,
          'reference': reference,
        },
      );
      return response['success'] ?? false;
    } catch (e) {
      throw Exception('Failed to record payment');
    }
  }

  Future<List<FeePayment>> getPaymentHistory(String? studentId) async {
    try {
      String endpoint = '/fees/payments';
      if (studentId != null) {
        endpoint += '?studentId=$studentId';
      }
      final response = await _apiProvider.get(endpoint);
      if (response['success']) {
        List<dynamic> data = response['data'];
        return data.map((payment) => FeePayment.fromJson(payment)).toList();
      }
      return [];
    } catch (e) {
      return _getMockPaymentHistory();
    }
  }

  Future<PaymentReceipt?> generateReceipt(String paymentId) async {
    try {
      final response = await _apiProvider.get('/fees/payments/$paymentId/receipt');
      if (response['success']) {
        return PaymentReceipt.fromJson(response['data']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // ==================== STATISTICS ====================

  Future<Map<String, dynamic>> getPaymentStatistics() async {
    try {
      final response = await _apiProvider.get('/fees/statistics');
      if (response['success']) {
        return response['data'];
      }
      return {};
    } catch (e) {
      return _getMockStatistics();
    }
  }

  // ==================== MOCK DATA ====================

  List<Student> _getMockStudents() {
    return [
      Student(
        id: '1',
        firstName: 'Chioma',
        lastName: 'Okafor',
        admissionNumber: 'SCH/2023/001',
        classLevel: 'JSS 1',
        section: 'A',
        dateOfBirth: DateTime(2010, 5, 15),
        gender: 'Female',
        parentName: 'Mr. Emmanuel Okafor',
        parentEmail: 'parent@school.com',
        parentPhone: '08012345678',
        status: 'Active',
        admissionDate: DateTime(2023, 9, 1),
      ),
      Student(
        id: '2',
        firstName: 'Ahmed',
        lastName: 'Ibrahim',
        admissionNumber: 'SCH/2023/002',
        classLevel: 'JSS 2',
        section: 'B',
        dateOfBirth: DateTime(2009, 8, 20),
        gender: 'Male',
        parentName: 'Alhaji Ibrahim Musa',
        parentEmail: 'ibrahim@example.com',
        parentPhone: '08098765432',
        status: 'Active',
        admissionDate: DateTime(2023, 9, 1),
      ),
      Student(
        id: '3',
        firstName: 'Blessing',
        lastName: 'Eze',
        admissionNumber: 'SCH/2022/045',
        classLevel: 'SS 1',
        section: 'A',
        dateOfBirth: DateTime(2008, 3, 10),
        gender: 'Female',
        parentName: 'Mrs. Grace Eze',
        parentEmail: 'grace.eze@example.com',
        parentPhone: '08055551234',
        status: 'Active',
        admissionDate: DateTime(2022, 9, 1),
      ),
      Student(
        id: '4',
        firstName: 'Emeka',
        lastName: 'Nwankwo',
        admissionNumber: 'SCH/2023/015',
        classLevel: 'JSS 3',
        section: 'A',
        dateOfBirth: DateTime(2009, 11, 5),
        gender: 'Male',
        parentName: 'Mr. Peter Nwankwo',
        parentEmail: 'peter@email.com',
        parentPhone: '08077778888',
        status: 'Active',
        admissionDate: DateTime(2023, 9, 1),
      ),
      Student(
        id: '5',
        firstName: 'Marvellous',
        lastName: 'Abba',
        admissionNumber: 'SCH/2024/001',
        classLevel: 'JSS 1',
        section: 'B',
        dateOfBirth: DateTime(2010, 7, 25),
        gender: 'Female',
        parentName: 'Dr. Emeke Abba',
        parentEmail: 'abba@email.com',
        parentPhone: '08099990000',
        status: 'Active',
        admissionDate: DateTime(2024, 1, 10),
      ),
    ];
  }

  List<FeeStructure> _getMockFeeStructures() {
    return [
      FeeStructure(
        id: '1',
        classLevel: 'JSS 1',
        term: 'First Term',
        academicSession: '2024/2025',
        tuitionFee: 120000,
        developmentFee: 30000,
        examFee: 15000,
        sportsFee: 10000,
        uniformFee: 25000,
        booksFee: 20000,
        transportFee: 50000,
        extraCurricularFee: 5000,
        effectiveDate: DateTime(2024, 9, 1),
      ),
      FeeStructure(
        id: '2',
        classLevel: 'JSS 2',
        term: 'First Term',
        academicSession: '2024/2025',
        tuitionFee: 130000,
        developmentFee: 30000,
        examFee: 15000,
        sportsFee: 10000,
        uniformFee: 20000,
        booksFee: 22000,
        transportFee: 50000,
        extraCurricularFee: 5000,
        effectiveDate: DateTime(2024, 9, 1),
      ),
      FeeStructure(
        id: '3',
        classLevel: 'SS 1',
        term: 'First Term',
        academicSession: '2024/2025',
        tuitionFee: 150000,
        developmentFee: 35000,
        examFee: 20000,
        sportsFee: 10000,
        uniformFee: 20000,
        booksFee: 25000,
        transportFee: 50000,
        extraCurricularFee: 5000,
        effectiveDate: DateTime(2024, 9, 1),
      ),
    ];
  }

  FeeStructure _getMockFeeStructure(String classLevel, String term) {
    var structures = _getMockFeeStructures();
    return structures.firstWhere(
          (s) => s.classLevel == classLevel,
      orElse: () => structures[0],
    );
  }

  List<FeeRecord> _getMockFeeRecords() {
    return [
      FeeRecord(
        id: '1',
        studentId: '1',
        studentName: 'Chioma Okafor',
        admissionNumber: 'SCH/2023/001',
        classLevel: 'JSS 1',
        term: 'First Term',
        academicSession: '2024/2025',
        totalFeeAmount: 275000,
        amountPaid: 275000,
        dueDate: DateTime(2024, 10, 31),
        lastPaymentDate: DateTime(2024, 9, 15),
      ),
      FeeRecord(
        id: '2',
        studentId: '2',
        studentName: 'Emeke Kanu',
        admissionNumber: 'SCH/2023/002',
        classLevel: 'JSS 2',
        term: 'First Term',
        academicSession: '2024/2025',
        totalFeeAmount: 282000,
        amountPaid: 150000,
        dueDate: DateTime(2024, 10, 31),
        lastPaymentDate: DateTime(2024, 9, 5),
      ),
      FeeRecord(
        id: '3',
        studentId: '3',
        studentName: 'Blessing Eze',
        admissionNumber: 'SCH/2022/045',
        classLevel: 'SS 1',
        term: 'First Term',
        academicSession: '2024/2025',
        totalFeeAmount: 315000,
        amountPaid: 0,
        dueDate: DateTime(2024, 10, 31),
      ),
      FeeRecord(
        id: '4',
        studentId: '4',
        studentName: 'Emeka Nwankwo',
        admissionNumber: 'SCH/2023/015',
        classLevel: 'JSS 3',
        term: 'First Term',
        academicSession: '2024/2025',
        totalFeeAmount: 282000,
        amountPaid: 0,
        dueDate: DateTime(2024, 11, 15),
      ),
      FeeRecord(
        id: '5',
        studentId: '5',
        studentName: 'Marvellous Abba',
        admissionNumber: 'SCH/2024/001',
        classLevel: 'JSS 1',
        term: 'First Term',
        academicSession: '2024/2025',
        totalFeeAmount: 275000,
        amountPaid: 100000,
        dueDate: DateTime(2024, 10, 31),
        lastPaymentDate: DateTime(2024, 9, 20),
      ),
    ];
  }

  List<FeePayment> _getMockPaymentHistory() {
    return [
      FeePayment(
        id: '1',
        feeRecordId: '1',
        studentId: '1',
        studentName: 'Chioma Okafor',
        admissionNumber: 'SCH/2023/001',
        amount: 275000,
        paymentMethod: 'Bank Transfer',
        paymentReference: 'PAY-2024-001',
        paymentGateway: 'Paystack',
        paymentDate: DateTime(2024, 9, 15),
        status: 'Success',
        transactionId: 'TXN-123456',
        paidBy: 'Mr. Emmanuel Okafor',
        receiptNumber: 'RCP-2024-001',
      ),
      FeePayment(
        id: '2',
        feeRecordId: '2',
        studentId: '2',
        studentName: 'Godswin Emeke',
        admissionNumber: 'SCH/2023/002',
        amount: 150000,
        paymentMethod: 'Card',
        paymentReference: 'PAY-2024-002',
        paymentGateway: 'Flutterwave',
        paymentDate: DateTime(2024, 9, 5),
        status: 'Success',
        transactionId: 'TXN-789012',
        paidBy: 'John Emeke',
        receiptNumber: 'RCP-2024-002',
      ),
    ];
  }

  Map<String, dynamic> _getMockStatistics() {
    return {
      'totalStudents': 5,
      'totalFeeAmount': 1429000,
      'totalCollected': 525000,
      'totalOutstanding': 904000,
      'paidStudents': 1,
      'partiallyPaidStudents': 2,
      'unpaidStudents': 2,
    };
  }
}