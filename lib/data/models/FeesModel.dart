// Student Model
class Student {
  final String? id;
  final String firstName;
  final String lastName;
  final String admissionNumber;
  final String classLevel; // "JSS 1", "SS 2", etc.
  final String section; // "A", "B", "C"
  final DateTime dateOfBirth;
  final String gender;
  final String parentName;
  final String parentEmail;
  final String parentPhone;
  final String status; // "Active", "Suspended", "Graduated"
  final DateTime admissionDate;

  Student({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.admissionNumber,
    required this.classLevel,
    required this.section,
    required this.dateOfBirth,
    required this.gender,
    required this.parentName,
    required this.parentEmail,
    required this.parentPhone,
    required this.status,
    required this.admissionDate,
  });

  String get fullName => '$firstName $lastName';
  String get classWithSection => '$classLevel $section';

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id']?.toString(),
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      admissionNumber: json['admissionNumber'] ?? '',
      classLevel: json['classLevel'] ?? '',
      section: json['section'] ?? '',
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.parse(json['dateOfBirth'])
          : DateTime.now(),
      gender: json['gender'] ?? '',
      parentName: json['parentName'] ?? '',
      parentEmail: json['parentEmail'] ?? '',
      parentPhone: json['parentPhone'] ?? '',
      status: json['status'] ?? 'Active',
      admissionDate: json['admissionDate'] != null
          ? DateTime.parse(json['admissionDate'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'admissionNumber': admissionNumber,
      'classLevel': classLevel,
      'section': section,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'gender': gender,
      'parentName': parentName,
      'parentEmail': parentEmail,
      'parentPhone': parentPhone,
      'status': status,
      'admissionDate': admissionDate.toIso8601String(),
    };
  }
}

// Fee Structure Model
class FeeStructure {
  final String? id;
  final String classLevel;
  final String term; // "First Term", "Second Term", "Third Term"
  final String academicSession; // "2024/2025"
  final double tuitionFee;
  final double developmentFee;
  final double examFee;
  final double sportsFee;
  final double uniformFee;
  final double booksFee;
  final double transportFee;
  final double extraCurricularFee;
  final double otherFees;
  final DateTime effectiveDate;

  FeeStructure({
    this.id,
    required this.classLevel,
    required this.term,
    required this.academicSession,
    required this.tuitionFee,
    this.developmentFee = 0,
    this.examFee = 0,
    this.sportsFee = 0,
    this.uniformFee = 0,
    this.booksFee = 0,
    this.transportFee = 0,
    this.extraCurricularFee = 0,
    this.otherFees = 0,
    required this.effectiveDate,
  });

  double get totalFee =>
      tuitionFee +
          developmentFee +
          examFee +
          sportsFee +
          uniformFee +
          booksFee +
          transportFee +
          extraCurricularFee +
          otherFees;

  factory FeeStructure.fromJson(Map<String, dynamic> json) {
    return FeeStructure(
      id: json['id']?.toString(),
      classLevel: json['classLevel'] ?? '',
      term: json['term'] ?? '',
      academicSession: json['academicSession'] ?? '',
      tuitionFee: (json['tuitionFee'] ?? 0).toDouble(),
      developmentFee: (json['developmentFee'] ?? 0).toDouble(),
      examFee: (json['examFee'] ?? 0).toDouble(),
      sportsFee: (json['sportsFee'] ?? 0).toDouble(),
      uniformFee: (json['uniformFee'] ?? 0).toDouble(),
      booksFee: (json['booksFee'] ?? 0).toDouble(),
      transportFee: (json['transportFee'] ?? 0).toDouble(),
      extraCurricularFee: (json['extraCurricularFee'] ?? 0).toDouble(),
      otherFees: (json['otherFees'] ?? 0).toDouble(),
      effectiveDate: json['effectiveDate'] != null
          ? DateTime.parse(json['effectiveDate'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'classLevel': classLevel,
      'term': term,
      'academicSession': academicSession,
      'tuitionFee': tuitionFee,
      'developmentFee': developmentFee,
      'examFee': examFee,
      'sportsFee': sportsFee,
      'uniformFee': uniformFee,
      'booksFee': booksFee,
      'transportFee': transportFee,
      'extraCurricularFee': extraCurricularFee,
      'otherFees': otherFees,
      'effectiveDate': effectiveDate.toIso8601String(),
    };
  }
}

// Fee Record Model
class FeeRecord {
  final String? id;
  final String studentId;
  final String studentName;
  final String admissionNumber;
  final String classLevel;
  final String term;
  final String academicSession;
  final double totalFeeAmount;
  final double amountPaid;
  final double balance;
  final String status; // "Paid", "Partially Paid", "Unpaid", "Overdue"
  final DateTime dueDate;
  final DateTime? lastPaymentDate;

  FeeRecord({
    this.id,
    required this.studentId,
    required this.studentName,
    required this.admissionNumber,
    required this.classLevel,
    required this.term,
    required this.academicSession,
    required this.totalFeeAmount,
    this.amountPaid = 0,
    required this.dueDate,
    this.lastPaymentDate,
  })  : balance = totalFeeAmount - amountPaid,
        status = _calculateStatus(totalFeeAmount, amountPaid, dueDate);

  static String _calculateStatus(double total, double paid, DateTime dueDate) {
    if (paid >= total) return 'Paid';
    if (paid > 0 && paid < total) return 'Partially Paid';
    if (DateTime.now().isAfter(dueDate)) return 'Overdue';
    return 'Unpaid';
  }

  bool get isPaid => status == 'Paid';
  bool get isPartiallyPaid => status == 'Partially Paid';
  bool get isUnpaid => status == 'Unpaid';
  bool get isOverdue => status == 'Overdue';

  double get percentPaid => (amountPaid / totalFeeAmount) * 100;

  factory FeeRecord.fromJson(Map<String, dynamic> json) {
    double total = (json['totalFeeAmount'] ?? 0).toDouble();
    double paid = (json['amountPaid'] ?? 0).toDouble();
    DateTime due = json['dueDate'] != null
        ? DateTime.parse(json['dueDate'])
        : DateTime.now();

    return FeeRecord(
      id: json['id']?.toString(),
      studentId: json['studentId'] ?? '',
      studentName: json['studentName'] ?? '',
      admissionNumber: json['admissionNumber'] ?? '',
      classLevel: json['classLevel'] ?? '',
      term: json['term'] ?? '',
      academicSession: json['academicSession'] ?? '',
      totalFeeAmount: total,
      amountPaid: paid,
      dueDate: due,
      lastPaymentDate: json['lastPaymentDate'] != null
          ? DateTime.parse(json['lastPaymentDate'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'admissionNumber': admissionNumber,
      'classLevel': classLevel,
      'term': term,
      'academicSession': academicSession,
      'totalFeeAmount': totalFeeAmount,
      'amountPaid': amountPaid,
      'balance': balance,
      'status': status,
      'dueDate': dueDate.toIso8601String(),
      'lastPaymentDate': lastPaymentDate?.toIso8601String(),
    };
  }

  FeeRecord copyWith({
    double? amountPaid,
    DateTime? lastPaymentDate,
  }) {
    return FeeRecord(
      id: id,
      studentId: studentId,
      studentName: studentName,
      admissionNumber: admissionNumber,
      classLevel: classLevel,
      term: term,
      academicSession: academicSession,
      totalFeeAmount: totalFeeAmount,
      amountPaid: amountPaid ?? this.amountPaid,
      dueDate: dueDate,
      lastPaymentDate: lastPaymentDate ?? this.lastPaymentDate,
    );
  }
}

// Payment Transaction Model
class FeePayment {
  final String? id;
  final String feeRecordId;
  final String studentId;
  final String studentName;
  final String admissionNumber;
  final double amount;
  final String paymentMethod; // "Card", "Bank Transfer", "Cash", "USSD"
  final String paymentReference;
  final String paymentGateway; // "Paystack", "Flutterwave", "Manual"
  final DateTime paymentDate;
  final String status; // "Success", "Pending", "Failed"
  final String? transactionId;
  final String paidBy; // Parent name or admin
  final String? receiptNumber;
  final String? failureReason;

  FeePayment({
    this.id,
    required this.feeRecordId,
    required this.studentId,
    required this.studentName,
    required this.admissionNumber,
    required this.amount,
    required this.paymentMethod,
    required this.paymentReference,
    required this.paymentGateway,
    required this.paymentDate,
    required this.status,
    this.transactionId,
    required this.paidBy,
    this.receiptNumber,
    this.failureReason,
  });

  bool get isSuccessful => status == 'Success';
  bool get isPending => status == 'Pending';
  bool get isFailed => status == 'Failed';

  factory FeePayment.fromJson(Map<String, dynamic> json) {
    return FeePayment(
      id: json['id']?.toString(),
      feeRecordId: json['feeRecordId'] ?? '',
      studentId: json['studentId'] ?? '',
      studentName: json['studentName'] ?? '',
      admissionNumber: json['admissionNumber'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      paymentMethod: json['paymentMethod'] ?? '',
      paymentReference: json['paymentReference'] ?? '',
      paymentGateway: json['paymentGateway'] ?? '',
      paymentDate: json['paymentDate'] != null
          ? DateTime.parse(json['paymentDate'])
          : DateTime.now(),
      status: json['status'] ?? 'Pending',
      transactionId: json['transactionId'],
      paidBy: json['paidBy'] ?? '',
      receiptNumber: json['receiptNumber'],
      failureReason: json['failureReason'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'feeRecordId': feeRecordId,
      'studentId': studentId,
      'studentName': studentName,
      'admissionNumber': admissionNumber,
      'amount': amount,
      'paymentMethod': paymentMethod,
      'paymentReference': paymentReference,
      'paymentGateway': paymentGateway,
      'paymentDate': paymentDate.toIso8601String(),
      'status': status,
      'transactionId': transactionId,
      'paidBy': paidBy,
      'receiptNumber': receiptNumber,
      'failureReason': failureReason,
    };
  }
}

// Payment Receipt Model
class PaymentReceipt {
  final String receiptNumber;
  final String studentName;
  final String admissionNumber;
  final String classLevel;
  final double amount;
  final String paymentMethod;
  final DateTime paymentDate;
  final String paidBy;
  final String term;
  final String academicSession;
  final double previousBalance;
  final double currentBalance;

  PaymentReceipt({
    required this.receiptNumber,
    required this.studentName,
    required this.admissionNumber,
    required this.classLevel,
    required this.amount,
    required this.paymentMethod,
    required this.paymentDate,
    required this.paidBy,
    required this.term,
    required this.academicSession,
    required this.previousBalance,
    required this.currentBalance,
  });

  factory PaymentReceipt.fromJson(Map<String, dynamic> json) {
    return PaymentReceipt(
      receiptNumber: json['receiptNumber'] ?? '',
      studentName: json['studentName'] ?? '',
      admissionNumber: json['admissionNumber'] ?? '',
      classLevel: json['classLevel'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      paymentMethod: json['paymentMethod'] ?? '',
      paymentDate: json['paymentDate'] != null
          ? DateTime.parse(json['paymentDate'])
          : DateTime.now(),
      paidBy: json['paidBy'] ?? '',
      term: json['term'] ?? '',
      academicSession: json['academicSession'] ?? '',
      previousBalance: (json['previousBalance'] ?? 0).toDouble(),
      currentBalance: (json['currentBalance'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'receiptNumber': receiptNumber,
      'studentName': studentName,
      'admissionNumber': admissionNumber,
      'classLevel': classLevel,
      'amount': amount,
      'paymentMethod': paymentMethod,
      'paymentDate': paymentDate.toIso8601String(),
      'paidBy': paidBy,
      'term': term,
      'academicSession': academicSession,
      'previousBalance': previousBalance,
      'currentBalance': currentBalance,
    };
  }
}