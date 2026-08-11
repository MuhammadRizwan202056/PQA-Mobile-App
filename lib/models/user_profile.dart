enum UserRole { employee, doctor }

class UserProfile {
  final String id;
  final String name;
  final String email;
  final String password;
  final UserRole role;
  final String imageUrl;
  final String phone;
  final String specialist;
  final String hospitalId;
  final int startHour;
  final int endHour;
  final bool retiredEmployee;
  final String employeeNo;
  final String designation;
  final String departmentCode;
  final String departmentName;
  final String dateOfBirth;
  final String jobStartDate;
  final String jobEndDate;
  final String jobEndReason;
  final String activeFlag;

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.imageUrl = '',
    this.phone = '',
    this.specialist = '',
    this.hospitalId = '',
    this.startHour = 8,
    this.endHour = 17,
    this.retiredEmployee = false,
    this.employeeNo = '',
    this.designation = '',
    this.departmentCode = '',
    this.departmentName = '',
    this.dateOfBirth = '',
    this.jobStartDate = '',
    this.jobEndDate = '',
    this.jobEndReason = '',
    this.activeFlag = '',
  });

  String get employeeStatus =>
      retiredEmployee ? 'Retired Employee' : 'Active Employee';

  String get displayDepartment {
    if (departmentCode.isEmpty && departmentName.isEmpty) return '';
    if (departmentCode.isEmpty) return departmentName;
    if (departmentName.isEmpty) return departmentCode;
    return '$departmentCode - $departmentName';
  }

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? password,
    UserRole? role,
    String? imageUrl,
    String? phone,
    String? specialist,
    String? hospitalId,
    int? startHour,
    int? endHour,
    bool? retiredEmployee,
    String? employeeNo,
    String? designation,
    String? departmentCode,
    String? departmentName,
    String? dateOfBirth,
    String? jobStartDate,
    String? jobEndDate,
    String? jobEndReason,
    String? activeFlag,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      imageUrl: imageUrl ?? this.imageUrl,
      phone: phone ?? this.phone,
      specialist: specialist ?? this.specialist,
      hospitalId: hospitalId ?? this.hospitalId,
      startHour: startHour ?? this.startHour,
      endHour: endHour ?? this.endHour,
      retiredEmployee: retiredEmployee ?? this.retiredEmployee,
      employeeNo: employeeNo ?? this.employeeNo,
      designation: designation ?? this.designation,
      departmentCode: departmentCode ?? this.departmentCode,
      departmentName: departmentName ?? this.departmentName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      jobStartDate: jobStartDate ?? this.jobStartDate,
      jobEndDate: jobEndDate ?? this.jobEndDate,
      jobEndReason: jobEndReason ?? this.jobEndReason,
      activeFlag: activeFlag ?? this.activeFlag,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'role': role.name,
      'imageUrl': imageUrl,
      'phone': phone,
      'specialist': specialist,
      'hospitalId': hospitalId,
      'startHour': startHour,
      'endHour': endHour,
      'retiredEmployee': retiredEmployee,
      'employeeNo': employeeNo,
      'designation': designation,
      'departmentCode': departmentCode,
      'departmentName': departmentName,
      'dateOfBirth': dateOfBirth,
      'jobStartDate': jobStartDate,
      'jobEndDate': jobEndDate,
      'jobEndReason': jobEndReason,
      'activeFlag': activeFlag,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      password: (map['password'] ?? '').toString(),
      role: _roleFromString((map['role'] ?? 'employee').toString()),
      imageUrl: (map['imageUrl'] ?? '').toString(),
      phone: (map['phone'] ?? '').toString(),
      specialist: (map['specialist'] ?? '').toString(),
      hospitalId: (map['hospitalId'] ?? '').toString(),
      startHour: _toInt(map['startHour'], 8),
      endHour: _toInt(map['endHour'], 17),
      retiredEmployee: _toBool(map['retiredEmployee']),
      employeeNo: (map['employeeNo'] ?? '').toString(),
      designation: (map['designation'] ?? '').toString(),
      departmentCode: (map['departmentCode'] ?? '').toString(),
      departmentName: (map['departmentName'] ?? '').toString(),
      dateOfBirth: (map['dateOfBirth'] ?? '').toString(),
      jobStartDate: (map['jobStartDate'] ?? '').toString(),
      jobEndDate: (map['jobEndDate'] ?? '').toString(),
      jobEndReason: (map['jobEndReason'] ?? '').toString(),
      activeFlag: (map['activeFlag'] ?? '').toString(),
    );
  }

  static UserRole _roleFromString(String value) {
    if (value.toLowerCase() == 'doctor') {
      return UserRole.doctor;
    }
    return UserRole.employee;
  }

  static int _toInt(dynamic value, int fallback) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    final normalized = value?.toString().toLowerCase().trim() ?? '';
    return normalized == 'true' || normalized == '1';
  }
}
