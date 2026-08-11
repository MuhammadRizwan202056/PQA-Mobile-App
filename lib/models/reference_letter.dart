enum ReferenceLetterStatus {
  pending,
  approved,
  rejected,
  cancelled,
}

class ReferenceLetter {
  final String id;
  final String employeeId;
  final String employeeName;
  final String hospitalId;
  final String hospitalName;
  final String specialist;
  final String doctorId;
  final String doctorName;
  final DateTime createdAt;
  final String qrPayload;
  final ReferenceLetterStatus status;
  final String rejectionReason;

  final String relation;
  final String age;
  final String designation;
  final String bps;
  final String department;
  final String personnelNo;
  final String sufferingFrom;
  final String referredFor;
  final String cnic;
  final String employeePhotoUrl;
  final String patientType;

  const ReferenceLetter({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.hospitalId,
    required this.hospitalName,
    required this.specialist,
    required this.doctorId,
    required this.doctorName,
    required this.createdAt,
    required this.qrPayload,
    required this.status,
    this.rejectionReason = '',
    this.relation = '',
    this.age = '',
    this.designation = '',
    this.bps = '',
    this.department = '',
    this.personnelNo = '',
    this.sufferingFrom = '',
    this.referredFor = '',
    this.cnic = '',
    this.employeePhotoUrl = '',
    this.patientType = '',
  });

  ReferenceLetter copyWith({
    ReferenceLetterStatus? status,
    String? rejectionReason,
    String? patientType,
    String? employeePhotoUrl,
    String? relation,
    String? age,
    String? designation,
    String? bps,
    String? department,
    String? personnelNo,
    String? sufferingFrom,
    String? referredFor,
    String? cnic,
    String? hospitalId,
    String? hospitalName,
    String? specialist,
    String? doctorId,
    String? doctorName,
    String? employeeName,
  }) {
    return ReferenceLetter(
      id: id,
      employeeId: employeeId,
      employeeName: employeeName ?? this.employeeName,
      hospitalId: hospitalId ?? this.hospitalId,
      hospitalName: hospitalName ?? this.hospitalName,
      specialist: specialist ?? this.specialist,
      doctorId: doctorId ?? this.doctorId,
      doctorName: doctorName ?? this.doctorName,
      createdAt: createdAt,
      qrPayload: qrPayload,
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      relation: relation ?? this.relation,
      age: age ?? this.age,
      designation: designation ?? this.designation,
      bps: bps ?? this.bps,
      department: department ?? this.department,
      personnelNo: personnelNo ?? this.personnelNo,
      sufferingFrom: sufferingFrom ?? this.sufferingFrom,
      referredFor: referredFor ?? this.referredFor,
      cnic: cnic ?? this.cnic,
      employeePhotoUrl: employeePhotoUrl ?? this.employeePhotoUrl,
      patientType: patientType ?? this.patientType,
    );
  }

  bool get isPending => status == ReferenceLetterStatus.pending;
  bool get isApproved => status == ReferenceLetterStatus.approved;
  bool get isRejected => status == ReferenceLetterStatus.rejected;
  bool get isCancelled => status == ReferenceLetterStatus.cancelled;

  bool get canBeEdited => isPending;
  bool get canBeCancelled => isPending;
  bool get canBeDeleted => isPending || isRejected || isCancelled;
}
