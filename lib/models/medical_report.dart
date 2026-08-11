
class MedicalReportMedicine {
  final String name;
  final String quantity;
  final String usage;

  const MedicalReportMedicine({
    required this.name,
    required this.quantity,
    required this.usage,
  });

  MedicalReportMedicine copyWith({
    String? name,
    String? quantity,
    String? usage,
  }) {
    return MedicalReportMedicine(
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      usage: usage ?? this.usage,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity': quantity,
      'usage': usage,
    };
  }

  factory MedicalReportMedicine.fromMap(Map<String, dynamic> map) {
    return MedicalReportMedicine(
      name: (map['name'] ?? '').toString(),
      quantity: (map['quantity'] ?? '').toString(),
      usage: (map['usage'] ?? '').toString(),
    );
  }
}

class MedicalReport {
  final String id;
  final String appointmentId;
  final String employeeId;
  final String employeeName;
  final String employeeImageUrl;
  final String hospitalName;
  final String consultantName;
  final String department;
  final String appointmentDate;
  final String gender;
  final String age;
  final String contactNo;
  final String cnic;
  final String employeeNo;
  final String designation;
  final String diagnosis;
  final List<MedicalReportMedicine> medicines;
  final String doctorNotes;
  final bool referralNeeded;
  final String referralHospital;
  final String referralSpecialist;
  final String referralNotes;
  final DateTime createdAt;

  const MedicalReport({
    required this.id,
    required this.appointmentId,
    required this.employeeId,
    required this.employeeName,
    required this.employeeImageUrl,
    required this.hospitalName,
    required this.consultantName,
    required this.department,
    required this.appointmentDate,
    required this.gender,
    required this.age,
    required this.contactNo,
    required this.cnic,
    required this.employeeNo,
    required this.designation,
    required this.diagnosis,
    required this.medicines,
    required this.doctorNotes,
    required this.referralNeeded,
    required this.referralHospital,
    required this.referralSpecialist,
    required this.referralNotes,
    required this.createdAt,
  });

  /// Use this جہاں String chahiye ho
  String get medicinesText {
    return cleanedMedicines
        .map((e) {
          final parts = <String>[
            e.name,
            e.quantity,
            e.usage,
          ].where((v) => v.trim().isNotEmpty).toList();
          return parts.join(' - ');
        })
        .where((e) => e.trim().isNotEmpty)
        .join(', ');
  }

  List<MedicalReportMedicine> get cleanedMedicines {
    return medicines
        .map(
          (item) => item.copyWith(
            name: item.name.trim(),
            quantity: item.quantity.trim(),
            usage: item.usage.trim(),
          ),
        )
        .where((item) => item.name.isNotEmpty)
        .toList(growable: false);
  }

  bool get hasMedicines => cleanedMedicines.isNotEmpty;

  bool get hasReferralDetails {
    if (!referralNeeded) return false;
    return referralHospital.trim().isNotEmpty ||
        referralSpecialist.trim().isNotEmpty ||
        referralNotes.trim().isNotEmpty;
  }

  MedicalReport copyWith({
    String? id,
    String? appointmentId,
    String? employeeId,
    String? employeeName,
    String? employeeImageUrl,
    String? hospitalName,
    String? consultantName,
    String? department,
    String? appointmentDate,
    String? gender,
    String? age,
    String? contactNo,
    String? cnic,
    String? employeeNo,
    String? designation,
    String? diagnosis,
    List<MedicalReportMedicine>? medicines,
    String? doctorNotes,
    bool? referralNeeded,
    String? referralHospital,
    String? referralSpecialist,
    String? referralNotes,
    DateTime? createdAt,
  }) {
    return MedicalReport(
      id: id ?? this.id,
      appointmentId: appointmentId ?? this.appointmentId,
      employeeId: employeeId ?? this.employeeId,
      employeeName: employeeName ?? this.employeeName,
      employeeImageUrl: employeeImageUrl ?? this.employeeImageUrl,
      hospitalName: hospitalName ?? this.hospitalName,
      consultantName: consultantName ?? this.consultantName,
      department: department ?? this.department,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      contactNo: contactNo ?? this.contactNo,
      cnic: cnic ?? this.cnic,
      employeeNo: employeeNo ?? this.employeeNo,
      designation: designation ?? this.designation,
      diagnosis: diagnosis ?? this.diagnosis,
      medicines: medicines ?? this.medicines,
      doctorNotes: doctorNotes ?? this.doctorNotes,
      referralNeeded: referralNeeded ?? this.referralNeeded,
      referralHospital: referralHospital ?? this.referralHospital,
      referralSpecialist: referralSpecialist ?? this.referralSpecialist,
      referralNotes: referralNotes ?? this.referralNotes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'appointmentId': appointmentId,
      'employeeId': employeeId,
      'employeeName': employeeName,
      'employeeImageUrl': employeeImageUrl,
      'hospitalName': hospitalName,
      'consultantName': consultantName,
      'department': department,
      'appointmentDate': appointmentDate,
      'gender': gender,
      'age': age,
      'contactNo': contactNo,
      'cnic': cnic,
      'employeeNo': employeeNo,
      'designation': designation,
      'diagnosis': diagnosis,
      'medicines': cleanedMedicines.map((e) => e.toMap()).toList(),
      'doctorNotes': doctorNotes,
      'referralNeeded': referralNeeded,
      'referralHospital': referralHospital,
      'referralSpecialist': referralSpecialist,
      'referralNotes': referralNotes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory MedicalReport.fromMap(Map<String, dynamic> map) {
    return MedicalReport(
      id: (map['id'] ?? '').toString(),
      appointmentId: (map['appointmentId'] ?? '').toString(),
      employeeId: (map['employeeId'] ?? '').toString(),
      employeeName: (map['employeeName'] ?? '').toString(),
      employeeImageUrl: (map['employeeImageUrl'] ?? '').toString(),
      hospitalName: (map['hospitalName'] ?? '').toString(),
      consultantName: (map['consultantName'] ?? '').toString(),
      department: (map['department'] ?? '').toString(),
      appointmentDate: (map['appointmentDate'] ?? '').toString(),
      gender: (map['gender'] ?? '').toString(),
      age: (map['age'] ?? '').toString(),
      contactNo: (map['contactNo'] ?? '').toString(),
      cnic: (map['cnic'] ?? '').toString(),
      employeeNo: (map['employeeNo'] ?? '').toString(),
      designation: (map['designation'] ?? '').toString(),
      diagnosis: (map['diagnosis'] ?? '').toString(),
      medicines: _parseMedicines(map['medicines']),
      doctorNotes: (map['doctorNotes'] ?? '').toString(),
      referralNeeded: _parseBool(map['referralNeeded']),
      referralHospital: (map['referralHospital'] ?? '').toString(),
      referralSpecialist: (map['referralSpecialist'] ?? '').toString(),
      referralNotes: (map['referralNotes'] ?? '').toString(),
      createdAt:
          DateTime.tryParse((map['createdAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }

  static bool _parseBool(dynamic value) {
    if (value == true) return true;
    return value.toString().trim().toLowerCase() == 'true';
  }

  static List<MedicalReportMedicine> _parseMedicines(dynamic raw) {
    if (raw == null) return <MedicalReportMedicine>[];

    if (raw is List) {
      return raw
          .where((item) => item != null)
          .map((item) {
            if (item is Map<String, dynamic>) {
              return MedicalReportMedicine.fromMap(item);
            }
            if (item is Map) {
              return MedicalReportMedicine.fromMap(
                Map<String, dynamic>.from(item),
              );
            }
            return MedicalReportMedicine(
              name: item.toString(),
              quantity: '',
              usage: '',
            );
          })
          .where((item) => item.name.trim().isNotEmpty)
          .toList();
    }

    if (raw is String) {
      final items = raw
          .split(RegExp(r'[\n,]+'))
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .map(
            (item) => MedicalReportMedicine(
              name: item,
              quantity: '',
              usage: '',
            ),
          )
          .toList();
      return items;
    }

    return <MedicalReportMedicine>[];
  }
}
