

import '../models/app_notification.dart';
import '../models/appointment.dart';
import '../models/hospital.dart';
import '../models/medical_report.dart';
import '../models/reference_letter.dart';
import '../models/user_profile.dart';
import 'mock_seed.dart';
import 'retired_employee_seed.dart';

class AppRepository {
  final List<Hospital> _hospitals = [...MockSeed.hospitals()];
  final List<UserProfile> _employees = _seedEmployees();
  final List<UserProfile> _doctors = [...MockSeed.doctors()];
  final List<ReferenceLetter> _letters = [];
  final List<Appointment> _appointments = [];
  final List<MedicalReport> _reports = [];
  final List<AppNotification> _notifications = [];

  List<Hospital> get hospitals => List.unmodifiable(_hospitals);
  List<UserProfile> get employees => List.unmodifiable(_employees);
  List<UserProfile> get doctors => List.unmodifiable(_doctors);
  List<ReferenceLetter> get letters => List.unmodifiable(_letters);
  List<Appointment> get appointments => List.unmodifiable(_appointments);
  List<MedicalReport> get reports => List.unmodifiable(_reports);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  static List<UserProfile> _seedEmployees() {
    final employees = <UserProfile>[
      ...MockSeed.employees(),
      ...RetiredEmployeeSeed.rows.map(_retiredEmployeeFromRow),
    ];
    final seenIds = <String>{};
    return employees.where((user) => seenIds.add(user.id)).toList();
  }

  static UserProfile _retiredEmployeeFromRow(String row) {
    final parts = row.split('|');
    final employeeNo = parts.isNotEmpty ? parts[0].trim() : '';
    final name = parts.length > 1 ? parts[1].trim() : '';
    final designation = parts.length > 2 ? parts[2].trim() : '';
    final departmentCode = parts.length > 3 ? parts[3].trim() : '';
    final departmentName = parts.length > 4 ? parts[4].trim() : '';
    final dateOfBirth = parts.length > 5 ? parts[5].trim() : '';
    final jobStartDate = parts.length > 6 ? parts[6].trim() : '';
    final jobEndDate = parts.length > 7 ? parts[7].trim() : '';
    final jobEndReason = parts.length > 8 ? parts[8].trim() : '';
    final activeFlag = parts.length > 9 ? parts[9].trim() : '';

    return UserProfile(
      id: 'retired_$employeeNo',
      employeeNo: employeeNo,
      name: name,
      email: 'retired.$employeeNo@pqa.local',
      password: employeeNo,
      role: UserRole.employee,
      retiredEmployee: true,
      designation: designation,
      departmentCode: departmentCode,
      departmentName: departmentName,
      dateOfBirth: dateOfBirth,
      jobStartDate: jobStartDate,
      jobEndDate: jobEndDate,
      jobEndReason: jobEndReason,
      activeFlag: activeFlag,
    );
  }

  UserProfile? login({
    required UserRole role,
    required String email,
    required String password,
  }) {
    final users = role == UserRole.employee ? _employees : _doctors;
    for (final user in users) {
      if (user.email.trim().toLowerCase() == email.trim().toLowerCase() &&
          user.password == password) {
        return user;
      }
    }
    return null;
  }

  UserProfile createUser({
    required UserRole role,
    required String name,
    required String email,
    required String password,
    required String phone,
    String specialist = '',
    String hospitalId = '',
  }) {
    final user = UserProfile(
      id:
          '${role == UserRole.employee ? 'e' : 'd'}${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
      password: password,
      role: role,
      phone: phone,
      specialist: specialist,
      hospitalId: hospitalId,
      startHour: 8,
      endHour: 17,
      retiredEmployee: false,
    );

    if (role == UserRole.employee) {
      _employees.add(user);
    } else {
      _doctors.add(user);
    }

    return user;
  }

  bool emailExists(String email) {
    final allUsers = [..._employees, ..._doctors];
    return allUsers.any(
      (user) => user.email.trim().toLowerCase() == email.trim().toLowerCase(),
    );
  }

  void updateUser(UserProfile user) {
    final users = user.role == UserRole.employee ? _employees : _doctors;
    final index = users.indexWhere((element) => element.id == user.id);
    if (index != -1) {
      users[index] = user;
    } else {
      users.add(user);
    }
  }

  void addLetter(ReferenceLetter item) {
    _letters.insert(0, item);
  }

  void updateLetter(ReferenceLetter item) {
    final index = _letters.indexWhere((element) => element.id == item.id);
    if (index != -1) {
      _letters[index] = item;
    }
  }

  ReferenceLetter? getLetterById(String letterId) {
    for (final letter in _letters) {
      if (letter.id == letterId) {
        return letter;
      }
    }
    return null;
  }

  List<ReferenceLetter> getLettersForEmployee(String employeeId) {
    return _letters.where((item) => item.employeeId == employeeId).toList();
  }

  List<ReferenceLetter> getApprovedLettersForEmployee(String employeeId) {
    return _letters
        .where(
          (item) =>
              item.employeeId == employeeId &&
              item.status == ReferenceLetterStatus.approved,
        )
        .toList();
  }

  void addAppointment(Appointment item) {
    _appointments.insert(0, item);
  }

  void updateAppointment(Appointment item) {
    final index = _appointments.indexWhere((element) => element.id == item.id);
    if (index != -1) {
      _appointments[index] = item;
    }
  }

  Appointment? getAppointmentById(String appointmentId) {
    for (final appointment in _appointments) {
      if (appointment.id == appointmentId) {
        return appointment;
      }
    }
    return null;
  }

  List<Appointment> getAppointmentsForEmployee(String employeeId) {
    return _appointments.where((item) => item.employeeId == employeeId).toList();
  }

  List<Appointment> getAppointmentsForDoctor(String doctorId) {
    return _appointments.where((item) => item.doctorId == doctorId).toList();
  }

  void addReport(MedicalReport report) {
    _reports.insert(0, report);
  }

  void addOrUpdateReport(MedicalReport report) {
    final index = _reports.indexWhere(
      (element) => element.appointmentId == report.appointmentId,
    );
    if (index == -1) {
      _reports.insert(0, report);
    } else {
      _reports[index] = report;
    }
  }

  MedicalReport? getReportByAppointmentId(String appointmentId) {
    for (final report in _reports) {
      if (report.appointmentId == appointmentId) {
        return report;
      }
    }
    return null;
  }

  MedicalReport? getReportById(String reportId) {
    for (final report in _reports) {
      if (report.id == reportId) {
        return report;
      }
    }
    return null;
  }

  List<AppNotification> getNotificationsForUser(String userId) {
    final list = _notifications.where((item) => item.userId == userId).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  int getUnreadNotificationCount(String userId) {
    return _notifications
        .where((item) => item.userId == userId && !item.isRead)
        .length;
  }

  void addNotification(AppNotification notification) {
    _notifications.insert(0, notification);
  }

  void markNotificationRead({
    required String notificationId,
    required String userId,
  }) {
    for (int i = 0; i < _notifications.length; i++) {
      final item = _notifications[i];
      if (item.id == notificationId && item.userId == userId && !item.isRead) {
        _notifications[i] = item.copyWith(isRead: true);
        break;
      }
    }
  }

  void markNotificationsForEntityAsRead({
    required String userId,
    required String entityId,
    required String typePrefix,
  }) {
    for (int i = 0; i < _notifications.length; i++) {
      final item = _notifications[i];
      if (item.userId == userId &&
          item.entityId == entityId &&
          item.type.startsWith(typePrefix) &&
          !item.isRead) {
        _notifications[i] = item.copyWith(isRead: true);
      }
    }
  }

  void markNotificationsAsRead(String userId) {
    for (int i = 0; i < _notifications.length; i++) {
      final item = _notifications[i];
      if (item.userId == userId && !item.isRead) {
        _notifications[i] = item.copyWith(isRead: true);
      }
    }
  }

  void markAllRead(String userId) {
    markNotificationsAsRead(userId);
  }
}
