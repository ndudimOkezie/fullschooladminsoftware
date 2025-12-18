// Staff Model
class StaffMember {
  final String? id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String position;
  final String department;
  final DateTime dateHired;
  final String employmentType; // "Full-time", "Part-time", "Contract"
  final String status; // "Active", "On Leave", "Terminated"
  final String? bankName;
  final String? accountNumber;
  final String? accountName;

  StaffMember({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.position,
    required this.department,
    required this.dateHired,
    required this.employmentType,
    required this.status,
    this.bankName,
    this.accountNumber,
    this.accountName,
  });

  String get fullName => '$firstName $lastName';

  factory StaffMember.fromJson(Map<String, dynamic> json) {
    return StaffMember(
      id: json['id']?.toString(),
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      position: json['position'] ?? '',
      department: json['department'] ?? '',
      dateHired: json['dateHired'] != null
          ? DateTime.parse(json['dateHired'])
          : DateTime.now(),
      employmentType: json['employmentType'] ?? 'Full-time',
      status: json['status'] ?? 'Active',
      bankName: json['bankName'],
      accountNumber: json['accountNumber'],
      accountName: json['accountName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'position': position,
      'department': department,
      'dateHired': dateHired.toIso8601String(),
      'employmentType': employmentType,
      'status': status,
      'bankName': bankName,
      'accountNumber': accountNumber,
      'accountName': accountName,
    };
  }

  StaffMember copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? position,
    String? department,
    DateTime? dateHired,
    String? employmentType,
    String? status,
    String? bankName,
    String? accountNumber,
    String? accountName,
  }) {
    return StaffMember(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      position: position ?? this.position,
      department: department ?? this.department,
      dateHired: dateHired ?? this.dateHired,
      employmentType: employmentType ?? this.employmentType,
      status: status ?? this.status,
      bankName: bankName ?? this.bankName,
      accountNumber: accountNumber ?? this.accountNumber,
      accountName: accountName ?? this.accountName,
    );
  }
}

// Salary Structure Model
class SalaryStructure {
  final String? id;
  final String staffId;
  final double basicSalary;
  final double housingAllowance;
  final double transportAllowance;
  final double medicalAllowance;
  final double otherAllowances;
  final double taxDeduction;
  final double pensionDeduction;
  final double otherDeductions;
  final DateTime effectiveDate;

  SalaryStructure({
    this.id,
    required this.staffId,
    required this.basicSalary,
    this.housingAllowance = 0,
    this.transportAllowance = 0,
    this.medicalAllowance = 0,
    this.otherAllowances = 0,
    this.taxDeduction = 0,
    this.pensionDeduction = 0,
    this.otherDeductions = 0,
    required this.effectiveDate,
  });

  double get totalAllowances =>
      housingAllowance + transportAllowance + medicalAllowance + otherAllowances;

  double get totalDeductions =>
      taxDeduction + pensionDeduction + otherDeductions;

  double get grossSalary => basicSalary + totalAllowances;

  double get netSalary => grossSalary - totalDeductions;

  factory SalaryStructure.fromJson(Map<String, dynamic> json) {
    return SalaryStructure(
      id: json['id']?.toString(),
      staffId: json['staffId'] ?? '',
      basicSalary: (json['basicSalary'] ?? 0).toDouble(),
      housingAllowance: (json['housingAllowance'] ?? 0).toDouble(),
      transportAllowance: (json['transportAllowance'] ?? 0).toDouble(),
      medicalAllowance: (json['medicalAllowance'] ?? 0).toDouble(),
      otherAllowances: (json['otherAllowances'] ?? 0).toDouble(),
      taxDeduction: (json['taxDeduction'] ?? 0).toDouble(),
      pensionDeduction: (json['pensionDeduction'] ?? 0).toDouble(),
      otherDeductions: (json['otherDeductions'] ?? 0).toDouble(),
      effectiveDate: json['effectiveDate'] != null
          ? DateTime.parse(json['effectiveDate'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'staffId': staffId,
      'basicSalary': basicSalary,
      'housingAllowance': housingAllowance,
      'transportAllowance': transportAllowance,
      'medicalAllowance': medicalAllowance,
      'otherAllowances': otherAllowances,
      'taxDeduction': taxDeduction,
      'pensionDeduction': pensionDeduction,
      'otherDeductions': otherDeductions,
      'effectiveDate': effectiveDate.toIso8601String(),
    };
  }
}

// Payroll Record Model
class PayrollRecord {
  final String? id;
  final String staffId;
  final String staffName;
  final String month; // "January 2025"
  final int year;
  final int monthNumber;
  final double grossSalary;
  final double totalDeductions;
  final double netSalary;
  final String status; // "Pending", "Paid", "Failed"
  final DateTime generatedDate;
  final DateTime? paidDate;
  final String? paymentMethod; // "Bank Transfer", "Cash", "Cheque"
  final String? paymentReference;
  final String? notes;

  PayrollRecord({
    this.id,
    required this.staffId,
    required this.staffName,
    required this.month,
    required this.year,
    required this.monthNumber,
    required this.grossSalary,
    required this.totalDeductions,
    required this.netSalary,
    required this.status,
    required this.generatedDate,
    this.paidDate,
    this.paymentMethod,
    this.paymentReference,
    this.notes,
  });

  bool get isPending => status == 'Pending';
  bool get isPaid => status == 'Paid';
  bool get isFailed => status == 'Failed';

  factory PayrollRecord.fromJson(Map<String, dynamic> json) {
    return PayrollRecord(
      id: json['id']?.toString(),
      staffId: json['staffId'] ?? '',
      staffName: json['staffName'] ?? '',
      month: json['month'] ?? '',
      year: json['year'] ?? DateTime.now().year,
      monthNumber: json['monthNumber'] ?? DateTime.now().month,
      grossSalary: (json['grossSalary'] ?? 0).toDouble(),
      totalDeductions: (json['totalDeductions'] ?? 0).toDouble(),
      netSalary: (json['netSalary'] ?? 0).toDouble(),
      status: json['status'] ?? 'Pending',
      generatedDate: json['generatedDate'] != null
          ? DateTime.parse(json['generatedDate'])
          : DateTime.now(),
      paidDate: json['paidDate'] != null
          ? DateTime.parse(json['paidDate'])
          : null,
      paymentMethod: json['paymentMethod'],
      paymentReference: json['paymentReference'],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'staffId': staffId,
      'staffName': staffName,
      'month': month,
      'year': year,
      'monthNumber': monthNumber,
      'grossSalary': grossSalary,
      'totalDeductions': totalDeductions,
      'netSalary': netSalary,
      'status': status,
      'generatedDate': generatedDate.toIso8601String(),
      'paidDate': paidDate?.toIso8601String(),
      'paymentMethod': paymentMethod,
      'paymentReference': paymentReference,
      'notes': notes,
    };
  }

  PayrollRecord copyWith({
    String? id,
    String? staffId,
    String? staffName,
    String? month,
    int? year,
    int? monthNumber,
    double? grossSalary,
    double? totalDeductions,
    double? netSalary,
    String? status,
    DateTime? generatedDate,
    DateTime? paidDate,
    String? paymentMethod,
    String? paymentReference,
    String? notes,
  }) {
    return PayrollRecord(
      id: id ?? this.id,
      staffId: staffId ?? this.staffId,
      staffName: staffName ?? this.staffName,
      month: month ?? this.month,
      year: year ?? this.year,
      monthNumber: monthNumber ?? this.monthNumber,
      grossSalary: grossSalary ?? this.grossSalary,
      totalDeductions: totalDeductions ?? this.totalDeductions,
      netSalary: netSalary ?? this.netSalary,
      status: status ?? this.status,
      generatedDate: generatedDate ?? this.generatedDate,
      paidDate: paidDate ?? this.paidDate,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentReference: paymentReference ?? this.paymentReference,
      notes: notes ?? this.notes,
    );
  }
}

// Payment Transaction Model
class PaymentTransaction {
  final String? id;
  final String payrollRecordId;
  final String staffId;
  final String staffName;
  final double amount;
  final String paymentMethod;
  final String paymentReference;
  final DateTime paymentDate;
  final String initiatedBy; // Admin who processed payment
  final String status; // "Success", "Failed", "Pending"
  final String? failureReason;

  PaymentTransaction({
    this.id,
    required this.payrollRecordId,
    required this.staffId,
    required this.staffName,
    required this.amount,
    required this.paymentMethod,
    required this.paymentReference,
    required this.paymentDate,
    required this.initiatedBy,
    required this.status,
    this.failureReason,
  });

  factory PaymentTransaction.fromJson(Map<String, dynamic> json) {
    return PaymentTransaction(
      id: json['id']?.toString(),
      payrollRecordId: json['payrollRecordId'] ?? '',
      staffId: json['staffId'] ?? '',
      staffName: json['staffName'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      paymentMethod: json['paymentMethod'] ?? '',
      paymentReference: json['paymentReference'] ?? '',
      paymentDate: json['paymentDate'] != null
          ? DateTime.parse(json['paymentDate'])
          : DateTime.now(),
      initiatedBy: json['initiatedBy'] ?? '',
      status: json['status'] ?? 'Pending',
      failureReason: json['failureReason'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'payrollRecordId': payrollRecordId,
      'staffId': staffId,
      'staffName': staffName,
      'amount': amount,
      'paymentMethod': paymentMethod,
      'paymentReference': paymentReference,
      'paymentDate': paymentDate.toIso8601String(),
      'initiatedBy': initiatedBy,
      'status': status,
      'failureReason': failureReason,
    };
  }
}