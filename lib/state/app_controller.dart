
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/app_repository.dart';
import '../models/app_notification.dart';
import '../models/appointment.dart';
import '../models/hospital.dart';
import '../models/medical_report.dart';
import '../models/reference_letter.dart';
import '../models/user_profile.dart';

class ActionResult {
  final bool success;
  final String message;

  const ActionResult(this.success, this.message);
}

class AppController extends ChangeNotifier {
  static const String _usersStorageKey = 'pqa_saved_users_v1';
  static const String _deletedLettersStorageKey = 'pqa_deleted_letters_v1';
  static const String _deletedAppointmentsStorageKey =
      'pqa_deleted_appointments_v1';
  static const String _deletedReportsStorageKey = 'pqa_deleted_reports_v1';
  static const String _lettersStorageKey = 'pqa_letters_v1';
  static const String _appointmentsStorageKey = 'pqa_appointments_v1';
  static const String _reportsStorageKey = 'pqa_reports_v1';
  static const String _notificationsStorageKey = 'pqa_notifications_v1';
  static const String _currentUserIdStorageKey = 'pqa_current_user_id_v1';
  static const String _currentUserRoleStorageKey = 'pqa_current_user_role_v1';

  final AppRepository _repository = AppRepository();
  final Set<String> _deletedReferenceLetterIds = <String>{};
  final Set<String> _deletedAppointmentIds = <String>{};
  final Set<String> _deletedReportIds = <String>{};

  UserProfile? currentUser;

  void setCurrentUser(UserProfile user) {
    currentUser = user;
    unawaited(_saveCurrentUserToLocal());
    notifyListeners();
  }

  Future<void> _saveCurrentUserToLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final user = currentUser;

      if (user == null) {
        await prefs.remove(_currentUserIdStorageKey);
        await prefs.remove(_currentUserRoleStorageKey);
        return;
      }

      await prefs.setString(_currentUserIdStorageKey, user.id);
      await prefs.setString(_currentUserRoleStorageKey, user.role.name);
    } catch (_) {
      // Silent fail to avoid breaking app flow.
    }
  }

  Future<void> _clearCurrentUserFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_currentUserIdStorageKey);
      await prefs.remove(_currentUserRoleStorageKey);
    } catch (_) {
      // Silent fail to avoid breaking app startup.
    }
  }

  Future<void> seed() async {
    await _restoreUsersFromLocal();
    await _restoreWorkflowStateFromLocal();
    await _restoreDeletedStateFromLocal();
    await _clearCurrentUserFromLocal();
    currentUser = null;
    notifyListeners();
  }

  List<Hospital> get hospitals => _repository.hospitals;
  List<UserProfile> get doctors => _repository.doctors;
  List<UserProfile> get employees => _repository.employees;

  Hospital? hospitalById(String id) {
    for (final hospital in hospitals) {
      if (hospital.id == id) return hospital;
    }
    return null;
  }

  UserProfile? doctorById(String id) {
    for (final doctor in doctors) {
      if (doctor.id == id) return doctor;
    }
    return null;
  }

  UserProfile? employeeById(String id) {
    for (final employee in employees) {
      if (employee.id == id) return employee;
    }
    return null;
  }

  ReferenceLetter? referenceLetterById(String letterId) {
    if (_deletedReferenceLetterIds.contains(letterId)) {
      return null;
    }
    return _repository.getLetterById(letterId);
  }

  Appointment? appointmentById(String appointmentId) {
    final appointment = _repository.getAppointmentById(appointmentId);
    if (appointment == null) return null;
    if (_deletedAppointmentIds.contains(appointment.id)) return null;
    if (_deletedReferenceLetterIds.contains(appointment.referenceLetterId)) {
      return null;
    }
    return appointment;
  }

  MedicalReport? reportByAppointmentId(String appointmentId) {
    if (_deletedAppointmentIds.contains(appointmentId)) {
      return null;
    }
    final report = _repository.getReportByAppointmentId(appointmentId);
    if (report == null) return null;
    if (_deletedReportIds.contains(report.id)) return null;
    return report;
  }

  List<String> specialistsForHospital(String hospitalId) {
    final hospital = hospitalById(hospitalId);
    return hospital?.specialists ?? [];
  }

  List<ReferenceLetter> get myLetters {
    final user = currentUser;
    if (user == null) return [];
    if (user.role == UserRole.employee) {
      return _repository
          .getLettersForEmployee(user.id)
          .where((item) => !_deletedReferenceLetterIds.contains(item.id))
          .toList();
    }
    return _repository.letters
        .where(
          (item) =>
              item.doctorId == user.id &&
              !_deletedReferenceLetterIds.contains(item.id),
        )
        .toList();
  }

  List<ReferenceLetter> get myApprovedLetters {
    final user = currentUser;
    if (user == null || user.role != UserRole.employee) return [];
    return _repository
        .getApprovedLettersForEmployee(user.id)
        .where((item) => !_deletedReferenceLetterIds.contains(item.id))
        .toList();
  }

  List<Appointment> get myAppointments {
    final user = currentUser;
    if (user == null) return [];
    final appointments = user.role == UserRole.employee
        ? _repository.getAppointmentsForEmployee(user.id)
        : _repository.getAppointmentsForDoctor(user.id);
    return appointments
        .where(
          (item) =>
              !_deletedAppointmentIds.contains(item.id) &&
              !_deletedReferenceLetterIds.contains(item.referenceLetterId),
        )
        .toList();
  }

  List<MedicalReport> get myReports {
    final user = currentUser;
    if (user == null) return [];
    if (user.role == UserRole.employee) {
      return _repository.reports.where((item) {
        final appointment = _repository.getAppointmentById(item.appointmentId);
        final appointmentDeleted =
            _deletedAppointmentIds.contains(item.appointmentId);
        final reportDeleted = _deletedReportIds.contains(item.id);
        final letterDeleted = appointment != null &&
            _deletedReferenceLetterIds.contains(appointment.referenceLetterId);
        return item.employeeId == user.id &&
            !appointmentDeleted &&
            !reportDeleted &&
            !letterDeleted;
      }).toList();
    }
    final appointmentIds = myAppointments.map((item) => item.id).toSet();
    return _repository.reports
        .where(
          (item) =>
              appointmentIds.contains(item.appointmentId) &&
              !_deletedReportIds.contains(item.id),
        )
        .toList();
  }

  List<AppNotification> get myNotifications {
    final user = currentUser;
    if (user == null) return [];
    return _filterVisibleNotifications(
      _repository.getNotificationsForUser(user.id),
    );
  }

  int get unreadCount {
    return myNotifications.where((item) => !item.isRead).length;
  }

  int get unreadLetterNotificationsCount {
    return myNotifications
        .where((item) => !item.isRead && item.type.startsWith('reference_letter'))
        .length;
  }

  int get unreadAppointmentNotificationsCount {
    return myNotifications
        .where((item) => !item.isRead && item.type.startsWith('appointment'))
        .length;
  }

  int get unreadDashboardNotificationsCount {
    return myNotifications
        .where(
          (item) =>
              !item.isRead &&
              (item.type.startsWith('reference_letter') ||
                  item.type.startsWith('appointment')),
        )
        .length;
  }

  int get unreadMedicalReportNotificationsCount {
    return myNotifications
        .where((item) => !item.isRead && item.type.startsWith('medical_report'))
        .length;
  }

  List<AppNotification> notificationsForUser(String userId) {
    return _filterVisibleNotifications(
      _repository.getNotificationsForUser(userId),
    );
  }

  int unreadNotificationsCount(String userId) {
    return notificationsForUser(userId).where((item) => !item.isRead).length;
  }

  void markMyNotificationsRead(String userId) {
    _repository.markNotificationsAsRead(userId);
    unawaited(_saveWorkflowStateToLocal());
    notifyListeners();
  }

  ActionResult login({
    required UserRole role,
    required String email,
    required String password,
  }) {
    final user = _repository.login(
      role: role,
      email: email,
      password: password,
    );
    if (user == null) {
      return const ActionResult(false, 'Invalid email or password');
    }
    currentUser = user;
    unawaited(_saveCurrentUserToLocal());
    notifyListeners();
    return const ActionResult(true, 'Login successful');
  }

  ActionResult signUp({
    required UserRole role,
    required String name,
    required String email,
    required String password,
    required String phone,
    String specialist = '',
    String hospitalId = '',
  }) {
    if (_repository.emailExists(email)) {
      return const ActionResult(false, 'Email already exists');
    }
    final user = _repository.createUser(
      role: role,
      name: name,
      email: email,
      password: password,
      phone: phone,
      specialist: specialist,
      hospitalId: hospitalId,
    );
    currentUser = user;
    _saveUsersToLocal();
    unawaited(_saveCurrentUserToLocal());
    notifyListeners();
    return const ActionResult(true, 'Account created successfully');
  }

  void logout() {
    currentUser = null;
    unawaited(_saveCurrentUserToLocal());
    notifyListeners();
  }

  void updateCurrentUser({
    String? name,
    String? email,
    String? specialist,
    String? hospitalId,
    int? startHour,
    int? endHour,
    String? phone,
    bool? retiredEmployee,
    String? imageUrl,
  }) {
    final user = currentUser;
    if (user == null) return;
    final updatedUser = user.copyWith(
      name: name,
      email: email,
      specialist: specialist,
      hospitalId: hospitalId,
      startHour: startHour,
      endHour: endHour,
      phone: phone,
      retiredEmployee: retiredEmployee,
      imageUrl: imageUrl,
    );
    currentUser = updatedUser;
    _repository.updateUser(updatedUser);
    _saveUsersToLocal();
    unawaited(_saveCurrentUserToLocal());
    notifyListeners();
  }


  ActionResult resetDoctorPassword({
    required String email,
    required String newPassword,
    required String confirmPassword,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    final cleanedPassword = newPassword.trim();
    final cleanedConfirmPassword = confirmPassword.trim();

    if (normalizedEmail.isEmpty) {
      return const ActionResult(false, 'Doctor email is required.');
    }
    if (cleanedPassword.isEmpty) {
      return const ActionResult(false, 'Please enter new password.');
    }
    if (cleanedConfirmPassword.isEmpty) {
      return const ActionResult(false, 'Please confirm your new password.');
    }
    if (cleanedPassword.length < 6) {
      return const ActionResult(false, 'Password must be at least 6 characters.');
    }
    if (cleanedPassword != cleanedConfirmPassword) {
      return const ActionResult(false, 'Passwords do not match.');
    }

    UserProfile? doctor;
    for (final item in doctors) {
      if (item.email.trim().toLowerCase() == normalizedEmail) {
        doctor = item;
        break;
      }
    }

    if (doctor == null) {
      return const ActionResult(false, 'No doctor account found for this email.');
    }

    final updatedDoctor = doctor.copyWith(password: cleanedPassword);
    _repository.updateUser(updatedDoctor);

    if (currentUser?.id == updatedDoctor.id) {
      currentUser = updatedDoctor;
      unawaited(_saveCurrentUserToLocal());
    }

    unawaited(_saveUsersToLocal());
    notifyListeners();
    return const ActionResult(true, 'Doctor password updated successfully.');
  }

  ActionResult generateReferenceLetter({
    required String hospitalId,
    required String specialist,
  }) {
    final user = currentUser;
    if (user == null || user.role != UserRole.employee) {
      return const ActionResult(false, 'Employee login required');
    }
    final hospital = hospitalById(hospitalId);
    if (hospital == null) {
      return const ActionResult(false, 'Invalid hospital selected');
    }
    UserProfile? assignedDoctor;
    for (final doctor in doctors) {
      if (doctor.hospitalId == hospitalId && doctor.specialist == specialist) {
        assignedDoctor = doctor;
        break;
      }
    }
    if (assignedDoctor == null) {
      return const ActionResult(
        false,
        'No doctor available for selected specialist',
      );
    }
    final now = DateTime.now();
    final letterId = 'RL-${now.millisecondsSinceEpoch}';
    final letter = ReferenceLetter(
      id: letterId,
      employeeId: user.id,
      employeeName: user.name,
      hospitalId: hospital.id,
      hospitalName: hospital.name,
      specialist: specialist,
      doctorId: assignedDoctor.id,
      doctorName: assignedDoctor.name,
      createdAt: now,
      qrPayload:
          'PQA|$letterId|${user.id}|${assignedDoctor.id}|${now.toIso8601String()}',
      status: ReferenceLetterStatus.pending,
      relation: 'SELF',
      age: '60',
      designation: 'RETIRED',
      bps: '18',
      department: 'I.R & Welfare',
      personnelNo: user.employeeNo.trim().isEmpty ? 'N/A' : user.employeeNo.trim(),
      sufferingFrom: '',
      referredFor: '$specialist TREATMENT + HOSPITALIZATION',
      cnic: '42101-1234567-1',
      employeePhotoUrl: user.imageUrl,
    );
    _repository.addLetter(letter);
    _repository.addNotification(
      AppNotification(
        id: 'N-${DateTime.now().microsecondsSinceEpoch}',
        userId: assignedDoctor.id,
        role: 'doctor',
        title: 'New Reference Letter',
        body:
            '${user.name} generated a new reference request for $specialist at ${hospital.name}.',
        type: 'reference_letter_request',
        entityId: letterId,
        isRead: false,
        createdAt: DateTime.now(),
      ),
    );
    unawaited(_saveWorkflowStateToLocal());
    notifyListeners();
    return const ActionResult(
      true,
      'Reference letter generated and sent to doctor portal',
    );
  }

  bool canEditReferenceLetter(ReferenceLetter letter) {
    final user = currentUser;
    if (user == null || user.role != UserRole.employee) return false;
    if (letter.employeeId != user.id) return false;
    if (_deletedReferenceLetterIds.contains(letter.id)) return false;
    return letter.status == ReferenceLetterStatus.pending;
  }

  bool canCancelReferenceLetter(ReferenceLetter letter) {
    final user = currentUser;
    if (user == null || user.role != UserRole.employee) return false;
    if (letter.employeeId != user.id) return false;
    if (_deletedReferenceLetterIds.contains(letter.id)) return false;
    return letter.status == ReferenceLetterStatus.pending;
  }

  bool canDeleteReferenceLetter(ReferenceLetter letter) {
    final user = currentUser;
    if (user == null || user.role != UserRole.employee) return false;
    if (letter.employeeId != user.id) return false;
    if (_deletedReferenceLetterIds.contains(letter.id)) return false;
    return letter.status == ReferenceLetterStatus.pending ||
        letter.status == ReferenceLetterStatus.rejected ||
        letter.status == ReferenceLetterStatus.cancelled;
  }

  ActionResult updateReferenceLetter({
    required String letterId,
    String? hospitalId,
    String? specialist,
    String? relation,
    String? age,
    String? designation,
    String? bps,
    String? department,
    String? personnelNo,
    String? sufferingFrom,
    String? referredFor,
    String? cnic,
    String? employeePhotoUrl,
    String? patientType,
  }) {
    final user = currentUser;
    if (user == null || user.role != UserRole.employee) {
      return const ActionResult(false, 'Employee login required');
    }
    final existing = _repository.getLetterById(letterId);
    if (existing == null || _deletedReferenceLetterIds.contains(letterId)) {
      return const ActionResult(false, 'Reference letter not found');
    }
    if (!canEditReferenceLetter(existing)) {
      return const ActionResult(
        false,
        'Only pending reference letter can be edited',
      );
    }
    final nextHospitalId =
        (hospitalId != null && hospitalId.trim().isNotEmpty)
            ? hospitalId.trim()
            : existing.hospitalId;
    final nextSpecialist =
        (specialist != null && specialist.trim().isNotEmpty)
            ? specialist.trim()
            : existing.specialist;
    final hospital = hospitalById(nextHospitalId);
    if (hospital == null) {
      return const ActionResult(false, 'Invalid hospital selected');
    }
    UserProfile? assignedDoctor;
    for (final doctor in doctors) {
      if (doctor.hospitalId == nextHospitalId &&
          doctor.specialist == nextSpecialist) {
        assignedDoctor = doctor;
        break;
      }
    }
    if (assignedDoctor == null) {
      return const ActionResult(
        false,
        'No doctor available for selected specialist',
      );
    }
    final updatedLetter = ReferenceLetter(
      id: existing.id,
      employeeId: existing.employeeId,
      employeeName: existing.employeeName,
      hospitalId: hospital.id,
      hospitalName: hospital.name,
      specialist: nextSpecialist,
      doctorId: assignedDoctor.id,
      doctorName: assignedDoctor.name,
      createdAt: existing.createdAt,
      qrPayload:
          'PQA|${existing.id}|${existing.employeeId}|${assignedDoctor.id}|${existing.createdAt.toIso8601String()}',
      status: ReferenceLetterStatus.pending,
      rejectionReason: '',
      relation: relation ?? existing.relation,
      age: age ?? existing.age,
      designation: designation ?? existing.designation,
      bps: bps ?? existing.bps,
      department: department ?? existing.department,
      personnelNo: personnelNo ?? existing.personnelNo,
      sufferingFrom: sufferingFrom ?? existing.sufferingFrom,
      referredFor: referredFor ?? existing.referredFor,
      cnic: cnic ?? existing.cnic,
      employeePhotoUrl: employeePhotoUrl ?? existing.employeePhotoUrl,
      patientType: patientType ?? existing.patientType,
    );
    _repository.updateLetter(updatedLetter);
    _repository.addNotification(
      AppNotification(
        id: 'N-${DateTime.now().microsecondsSinceEpoch}',
        userId: assignedDoctor.id,
        role: 'doctor',
        title: 'Reference Letter Updated',
        body:
            '${user.name} updated a reference letter request for $nextSpecialist at ${hospital.name}.',
        type: 'reference_letter_updated',
        entityId: updatedLetter.id,
        isRead: false,
        createdAt: DateTime.now(),
      ),
    );
    unawaited(_saveWorkflowStateToLocal());
    notifyListeners();
    return const ActionResult(true, 'Reference letter updated successfully');
  }

  ActionResult cancelReferenceLetter({required String letterId}) {
    final user = currentUser;
    if (user == null || user.role != UserRole.employee) {
      return const ActionResult(false, 'Employee login required');
    }
    final existing = _repository.getLetterById(letterId);
    if (existing == null || _deletedReferenceLetterIds.contains(letterId)) {
      return const ActionResult(false, 'Reference letter not found');
    }
    if (!canCancelReferenceLetter(existing)) {
      return const ActionResult(
        false,
        'Only pending reference letter can be cancelled',
      );
    }
    final updatedLetter = existing.copyWith(
      status: ReferenceLetterStatus.cancelled,
      rejectionReason: '',
    );
    _repository.updateLetter(updatedLetter);
    _repository.addNotification(
      AppNotification(
        id: 'N-${DateTime.now().microsecondsSinceEpoch}',
        userId: existing.doctorId,
        role: 'doctor',
        title: 'Reference Letter Cancelled',
        body: '${user.name} cancelled reference letter ${existing.id}.',
        type: 'reference_letter_cancelled',
        entityId: existing.id,
        isRead: false,
        createdAt: DateTime.now(),
      ),
    );
    unawaited(_saveWorkflowStateToLocal());
    notifyListeners();
    return const ActionResult(true, 'Reference letter cancelled successfully');
  }

  ActionResult deleteReferenceLetter({required String letterId}) {
    final user = currentUser;
    if (user == null || user.role != UserRole.employee) {
      return const ActionResult(false, 'Employee login required');
    }
    final existing = _repository.getLetterById(letterId);
    if (existing == null || _deletedReferenceLetterIds.contains(letterId)) {
      return const ActionResult(false, 'Reference letter not found');
    }
    if (!canDeleteReferenceLetter(existing)) {
      return const ActionResult(
        false,
        'Only pending, rejected, or cancelled reference letter can be deleted',
      );
    }
    final linkedAppointments = _repository.appointments
        .where((item) => item.referenceLetterId == existing.id)
        .toList();
    final linkedAppointmentIds = linkedAppointments.map((item) => item.id).toList();
    final linkedReportIds = _repository.reports
        .where((report) => linkedAppointmentIds.contains(report.appointmentId))
        .map((report) => report.id)
        .toList();
    _deletedReferenceLetterIds.add(existing.id);
    _deletedAppointmentIds.addAll(linkedAppointmentIds);
    _deletedReportIds.addAll(linkedReportIds);
    unawaited(_saveDeletedStateToLocal());
    _repository.addNotification(
      AppNotification(
        id: 'N-${DateTime.now().microsecondsSinceEpoch}',
        userId: existing.doctorId,
        role: 'doctor',
        title: 'Reference Letter Deleted',
        body: '${user.name} deleted reference letter ${existing.id}.',
        type: 'reference_letter_deleted',
        entityId: existing.id,
        isRead: false,
        createdAt: DateTime.now(),
      ),
    );
    unawaited(_saveWorkflowStateToLocal());
    notifyListeners();
    return const ActionResult(true, 'Reference letter deleted successfully');
  }

  void reviewReferenceLetter({
    required String letterId,
    required bool approve,
    String reason = '',
  }) {
    if (_deletedReferenceLetterIds.contains(letterId)) return;
    final existing = _repository.getLetterById(letterId);
    if (existing == null) return;
    final updated = existing.copyWith(
      status: approve
          ? ReferenceLetterStatus.approved
          : ReferenceLetterStatus.rejected,
      rejectionReason: approve ? '' : reason,
    );
    _repository.updateLetter(updated);
    _markCurrentUserNotificationsForEntityAsRead(
      entityId: updated.id,
      typePrefix: 'reference_letter',
    );
    _repository.addNotification(
      AppNotification(
        id: 'N-${DateTime.now().microsecondsSinceEpoch}',
        userId: updated.employeeId,
        role: 'employee',
        title:
            approve ? 'Reference Letter Approved' : 'Reference Letter Rejected',
        body: approve
            ? '${updated.doctorName} approved your reference letter. Appointment booking is now available.'
            : '${updated.doctorName} rejected your reference letter. ${reason.isNotEmpty ? reason : 'Please contact support.'}',
        type: approve
            ? 'reference_letter_approved'
            : 'reference_letter_rejected',
        entityId: updated.id,
        isRead: false,
        createdAt: DateTime.now(),
      ),
    );
    unawaited(_saveWorkflowStateToLocal());
    notifyListeners();
  }

  ActionResult bookAppointment({
    required String letterId,
    required DateTime slot,
  }) {
    final user = currentUser;
    if (user == null || user.role != UserRole.employee) {
      return const ActionResult(false, 'Employee login required');
    }
    final letter = _repository.getLetterById(letterId);
    if (letter == null || _deletedReferenceLetterIds.contains(letterId)) {
      return const ActionResult(false, 'Reference letter not found');
    }
    if (letter.status != ReferenceLetterStatus.approved) {
      return const ActionResult(
        false,
        'Reference letter must be approved first',
      );
    }
    final doctor = doctorById(letter.doctorId);
    if (doctor == null) {
      return const ActionResult(false, 'Assigned doctor not found');
    }
    if (slot.hour < doctor.startHour || slot.hour >= doctor.endHour) {
      return ActionResult(
        false,
        'Doctor is not available at this time. Available hours are ${doctor.startHour}:00 to ${doctor.endHour}:00',
      );
    }
    final hasConflict = _repository.appointments.any(
      (item) =>
          !_deletedAppointmentIds.contains(item.id) &&
          item.doctorId == doctor.id &&
          item.appointmentDateTime.year == slot.year &&
          item.appointmentDateTime.month == slot.month &&
          item.appointmentDateTime.day == slot.day &&
          item.appointmentDateTime.hour == slot.hour &&
          item.appointmentDateTime.minute == slot.minute &&
          item.status != AppointmentStatus.declined,
    );
    if (hasConflict) {
      return const ActionResult(false, 'Selected slot is already booked');
    }
    final appointment = Appointment(
      id: 'APT-${DateTime.now().millisecondsSinceEpoch}',
      referenceLetterId: letterId,
      employeeId: user.id,
      employeeName: user.name,
      doctorId: doctor.id,
      doctorName: doctor.name,
      appointmentDateTime: slot,
      status: AppointmentStatus.pending,
    );
    _repository.addAppointment(appointment);
    _repository.addNotification(
      AppNotification(
        id: 'N-${DateTime.now().microsecondsSinceEpoch}',
        userId: doctor.id,
        role: 'doctor',
        title: 'New Appointment Request',
        body: '${user.name} requested an appointment with you.',
        type: 'appointment_request',
        entityId: appointment.id,
        isRead: false,
        createdAt: DateTime.now(),
      ),
    );
    unawaited(_saveWorkflowStateToLocal());
    notifyListeners();
    return const ActionResult(true, 'Appointment request sent to doctor');
  }

  bool canEditAppointment(Appointment appointment) {
    final user = currentUser;
    if (user == null || user.role != UserRole.employee) return false;
    if (appointment.employeeId != user.id) return false;
    if (_deletedAppointmentIds.contains(appointment.id)) return false;
    if (_deletedReferenceLetterIds.contains(appointment.referenceLetterId)) {
      return false;
    }
    return appointment.status != AppointmentStatus.completed;
  }

  ActionResult updateAppointment({
    required String appointmentId,
    required String letterId,
    required DateTime slot,
  }) {
    final user = currentUser;
    if (user == null || user.role != UserRole.employee) {
      return const ActionResult(false, 'Employee login required');
    }
    final existing = _repository.getAppointmentById(appointmentId);
    if (existing == null || _deletedAppointmentIds.contains(appointmentId)) {
      return const ActionResult(false, 'Appointment not found');
    }
    if (existing.employeeId != user.id) {
      return const ActionResult(false, 'You can only edit your own appointment');
    }
    if (!canEditAppointment(existing)) {
      return const ActionResult(false, 'Completed appointment cannot be edited');
    }
    final letter = _repository.getLetterById(letterId);
    if (letter == null || _deletedReferenceLetterIds.contains(letterId)) {
      return const ActionResult(false, 'Reference letter not found');
    }
    if (letter.employeeId != user.id) {
      return const ActionResult(false, 'Invalid reference letter selected');
    }
    if (letter.status != ReferenceLetterStatus.approved) {
      return const ActionResult(false, 'Reference letter must be approved first');
    }
    final doctor = doctorById(letter.doctorId);
    if (doctor == null) {
      return const ActionResult(false, 'Assigned doctor not found');
    }
    if (slot.hour < doctor.startHour || slot.hour >= doctor.endHour) {
      return ActionResult(
        false,
        'Doctor is not available at this time. Available hours are ${doctor.startHour}:00 to ${doctor.endHour}:00',
      );
    }
    final hasConflict = _repository.appointments.any(
      (item) =>
          item.id != existing.id &&
          !_deletedAppointmentIds.contains(item.id) &&
          item.doctorId == doctor.id &&
          item.appointmentDateTime.year == slot.year &&
          item.appointmentDateTime.month == slot.month &&
          item.appointmentDateTime.day == slot.day &&
          item.appointmentDateTime.hour == slot.hour &&
          item.appointmentDateTime.minute == slot.minute &&
          item.status != AppointmentStatus.declined,
    );
    if (hasConflict) {
      return const ActionResult(false, 'Selected slot is already booked');
    }
    final updatedAppointment = Appointment(
      id: existing.id,
      referenceLetterId: letter.id,
      employeeId: existing.employeeId,
      employeeName: existing.employeeName,
      doctorId: doctor.id,
      doctorName: doctor.name,
      appointmentDateTime: slot,
      status: AppointmentStatus.pending,
      declineReason: '',
    );
    _repository.updateAppointment(updatedAppointment);
    _repository.addNotification(
      AppNotification(
        id: 'N-${DateTime.now().microsecondsSinceEpoch}',
        userId: doctor.id,
        role: 'doctor',
        title: 'Appointment Updated',
        body: '${user.name} updated the appointment request.',
        type: 'appointment_updated',
        entityId: updatedAppointment.id,
        isRead: false,
        createdAt: DateTime.now(),
      ),
    );
    unawaited(_saveWorkflowStateToLocal());
    notifyListeners();
    return const ActionResult(true, 'Appointment updated successfully');
  }

  void respondAppointment({
    required String appointmentId,
    required bool accept,
    String reason = '',
  }) {
    if (_deletedAppointmentIds.contains(appointmentId)) return;
    final existing = _repository.getAppointmentById(appointmentId);
    if (existing == null) return;
    final updated = existing.copyWith(
      status: accept ? AppointmentStatus.accepted : AppointmentStatus.declined,
      declineReason: accept ? '' : reason,
    );
    _repository.updateAppointment(updated);
    _markCurrentUserNotificationsForEntityAsRead(
      entityId: updated.id,
      typePrefix: 'appointment',
    );
    _repository.addNotification(
      AppNotification(
        id: 'N-${DateTime.now().microsecondsSinceEpoch}',
        userId: updated.employeeId,
        role: 'employee',
        title: accept ? 'Appointment Accepted' : 'Appointment Declined',
        body: accept
            ? '${updated.doctorName} accepted your appointment request.'
            : '${updated.doctorName} declined your appointment request. ${reason.isNotEmpty ? reason : ''}',
        type: accept ? 'appointment_accepted' : 'appointment_declined',
        entityId: updated.id,
        isRead: false,
        createdAt: DateTime.now(),
      ),
    );
    unawaited(_saveWorkflowStateToLocal());
    notifyListeners();
  }

  ActionResult submitMedicalReport({
    required String appointmentId,
    required String hospitalName,
    required String consultantName,
    required String department,
    required String appointmentDate,
    required String gender,
    required String age,
    required String contactNo,
    required String cnic,
    required String employeeNo,
    required String designation,
    required String diagnosis,
    required List<MedicalReportMedicine> medicines,
    required String doctorNotes,
    required bool referralNeeded,
    required String referralHospital,
    required String referralSpecialist,
    required String referralNotes,
  }) {
    if (_deletedAppointmentIds.contains(appointmentId)) {
      return const ActionResult(false, 'Appointment not found');
    }

    final appointment = _repository.getAppointmentById(appointmentId);
    if (appointment == null) {
      return const ActionResult(false, 'Appointment not found');
    }

    final cleanedDiagnosis = diagnosis.trim();
    if (cleanedDiagnosis.isEmpty) {
      return const ActionResult(false, 'Diagnosis is required');
    }

    final cleanedMedicines = medicines
        .map(
          (item) => item.copyWith(
            name: item.name.trim(),
            quantity: item.quantity.trim(),
            usage: item.usage.trim(),
          ),
        )
        .where((item) => item.name.isNotEmpty)
        .toList(growable: false);

    if (cleanedMedicines.isEmpty) {
      return const ActionResult(false, 'At least one medicine is required');
    }

    if (referralNeeded &&
        (referralHospital.trim().isEmpty ||
            referralSpecialist.trim().isEmpty)) {
      return const ActionResult(
        false,
        'Please select referral hospital and specialist',
      );
    }

    final employee = employeeById(appointment.employeeId);
    final existing = reportByAppointmentId(appointmentId);
    final report = MedicalReport(
      id: existing?.id ?? 'REP-${DateTime.now().millisecondsSinceEpoch}',
      appointmentId: appointmentId,
      employeeId: appointment.employeeId,
      employeeName: appointment.employeeName,
      employeeImageUrl: employee?.imageUrl ?? '',
      hospitalName: hospitalName.trim(),
      consultantName: consultantName.trim(),
      department: department.trim(),
      appointmentDate: appointmentDate.trim(),
      gender: gender.trim(),
      age: age.trim(),
      contactNo: contactNo.trim(),
      cnic: cnic.trim(),
      employeeNo: employeeNo.trim(),
      designation: designation.trim(),
      diagnosis: cleanedDiagnosis,
      medicines: cleanedMedicines,
      doctorNotes: doctorNotes.trim(),
      referralNeeded: referralNeeded,
      referralHospital: referralNeeded ? referralHospital.trim() : '',
      referralSpecialist: referralNeeded ? referralSpecialist.trim() : '',
      referralNotes: referralNeeded ? referralNotes.trim() : '',
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    _repository.addOrUpdateReport(report);
    _repository.updateAppointment(
      appointment.copyWith(status: AppointmentStatus.completed),
    );
    _repository.addNotification(
      AppNotification(
        id: 'N-${DateTime.now().microsecondsSinceEpoch}',
        userId: appointment.employeeId,
        role: 'employee',
        title: existing == null
            ? 'Medical Report Ready'
            : 'Medical Report Updated',
        body: existing == null
            ? '${appointment.doctorName} added your medical report.'
            : '${appointment.doctorName} updated your medical report.',
        type: existing == null
            ? 'medical_report_ready'
            : 'medical_report_updated',
        entityId: report.id,
        isRead: false,
        createdAt: DateTime.now(),
      ),
    );
    unawaited(_saveWorkflowStateToLocal());
    notifyListeners();

    return ActionResult(
      true,
      existing == null
          ? 'Medical report saved successfully'
          : 'Medical report updated successfully',
    );
  }

  void markNotificationRead(String notificationId) {
    final user = currentUser;
    if (user == null) return;
    _repository.markNotificationRead(
      notificationId: notificationId,
      userId: user.id,
    );
    unawaited(_saveWorkflowStateToLocal());
    notifyListeners();
  }

  void _markCurrentUserNotificationsForEntityAsRead({
    required String entityId,
    required String typePrefix,
  }) {
    final user = currentUser;
    if (user == null) return;
    _repository.markNotificationsForEntityAsRead(
      userId: user.id,
      entityId: entityId,
      typePrefix: typePrefix,
    );
    unawaited(_saveWorkflowStateToLocal());
  }

  void markNotificationsRead() {
    final user = currentUser;
    if (user == null) return;
    markMyNotificationsRead(user.id);
  }

  List<AppNotification> _filterVisibleNotifications(
    List<AppNotification> notifications,
  ) {
    return notifications.where((notification) {
      if (_deletedReferenceLetterIds.contains(notification.entityId)) {
        return false;
      }
      if (_deletedAppointmentIds.contains(notification.entityId)) {
        return false;
      }
      if (_deletedReportIds.contains(notification.entityId)) {
        return false;
      }
      return true;
    }).toList();
  }


  Future<void> _saveWorkflowStateToLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _lettersStorageKey,
        jsonEncode(_repository.letters.map(_referenceLetterToMap).toList()),
      );
      await prefs.setString(
        _appointmentsStorageKey,
        jsonEncode(_repository.appointments.map(_appointmentToMap).toList()),
      );
      await prefs.setString(
        _reportsStorageKey,
        jsonEncode(_repository.reports.map(_medicalReportToMap).toList()),
      );
      await prefs.setString(
        _notificationsStorageKey,
        jsonEncode(_repository.notifications.map(_notificationToMap).toList()),
      );
    } catch (_) {
      // Silent fail to avoid breaking app flow.
    }
  }

  Future<void> _restoreWorkflowStateFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      for (final item in _decodeMapList(prefs.getString(_lettersStorageKey)).reversed) {
        _repository.addLetter(_referenceLetterFromMap(item));
      }

      for (final item in _decodeMapList(prefs.getString(_appointmentsStorageKey)).reversed) {
        _repository.addAppointment(_appointmentFromMap(item));
      }

      for (final item in _decodeMapList(prefs.getString(_reportsStorageKey)).reversed) {
        _repository.addOrUpdateReport(_medicalReportFromMap(item));
      }

      for (final item in _decodeMapList(prefs.getString(_notificationsStorageKey)).reversed) {
        _repository.addNotification(_notificationFromMap(item));
      }
    } catch (_) {
      // Silent fail to avoid breaking app startup.
    }
  }

  Map<String, dynamic> _referenceLetterToMap(ReferenceLetter item) {
    return {
      'id': item.id,
      'employeeId': item.employeeId,
      'employeeName': item.employeeName,
      'hospitalId': item.hospitalId,
      'hospitalName': item.hospitalName,
      'specialist': item.specialist,
      'doctorId': item.doctorId,
      'doctorName': item.doctorName,
      'createdAt': item.createdAt.toIso8601String(),
      'qrPayload': item.qrPayload,
      'status': item.status.name,
      'rejectionReason': item.rejectionReason,
      'relation': item.relation,
      'age': item.age,
      'designation': item.designation,
      'bps': item.bps,
      'department': item.department,
      'personnelNo': item.personnelNo,
      'sufferingFrom': item.sufferingFrom,
      'referredFor': item.referredFor,
      'cnic': item.cnic,
      'employeePhotoUrl': item.employeePhotoUrl,
      'patientType': item.patientType,
    };
  }

  ReferenceLetter _referenceLetterFromMap(Map<String, dynamic> map) {
    return ReferenceLetter(
      id: _readString(map['id']),
      employeeId: _readString(map['employeeId']),
      employeeName: _readString(map['employeeName']),
      hospitalId: _readString(map['hospitalId']),
      hospitalName: _readString(map['hospitalName']),
      specialist: _readString(map['specialist']),
      doctorId: _readString(map['doctorId']),
      doctorName: _readString(map['doctorName']),
      createdAt: _readDateTime(map['createdAt']),
      qrPayload: _readString(map['qrPayload']),
      status: _referenceLetterStatusFromName(_readString(map['status'])),
      rejectionReason: _readString(map['rejectionReason']),
      relation: _readString(map['relation']),
      age: _readString(map['age']),
      designation: _readString(map['designation']),
      bps: _readString(map['bps']),
      department: _readString(map['department']),
      personnelNo: _readString(map['personnelNo']),
      sufferingFrom: _readString(map['sufferingFrom']),
      referredFor: _readString(map['referredFor']),
      cnic: _readString(map['cnic']),
      employeePhotoUrl: _readString(map['employeePhotoUrl']),
      patientType: _readString(map['patientType']),
    );
  }

  Map<String, dynamic> _appointmentToMap(Appointment item) {
    return {
      'id': item.id,
      'referenceLetterId': item.referenceLetterId,
      'employeeId': item.employeeId,
      'employeeName': item.employeeName,
      'doctorId': item.doctorId,
      'doctorName': item.doctorName,
      'appointmentDateTime': item.appointmentDateTime.toIso8601String(),
      'status': item.status.name,
      'declineReason': item.declineReason,
    };
  }

  Appointment _appointmentFromMap(Map<String, dynamic> map) {
    return Appointment(
      id: _readString(map['id']),
      referenceLetterId: _readString(map['referenceLetterId']),
      employeeId: _readString(map['employeeId']),
      employeeName: _readString(map['employeeName']),
      doctorId: _readString(map['doctorId']),
      doctorName: _readString(map['doctorName']),
      appointmentDateTime: _readDateTime(map['appointmentDateTime']),
      status: _appointmentStatusFromName(_readString(map['status'])),
      declineReason: _readString(map['declineReason']),
    );
  }

  Map<String, dynamic> _medicalReportToMap(MedicalReport item) {
    return {
      'id': item.id,
      'appointmentId': item.appointmentId,
      'employeeId': item.employeeId,
      'employeeName': item.employeeName,
      'employeeImageUrl': item.employeeImageUrl,
      'hospitalName': item.hospitalName,
      'consultantName': item.consultantName,
      'department': item.department,
      'appointmentDate': item.appointmentDate,
      'gender': item.gender,
      'age': item.age,
      'contactNo': item.contactNo,
      'cnic': item.cnic,
      'employeeNo': item.employeeNo,
      'designation': item.designation,
      'diagnosis': item.diagnosis,
      'medicines': item.medicines
          .map(
            (medicine) => {
              'name': medicine.name,
              'quantity': medicine.quantity,
              'usage': medicine.usage,
            },
          )
          .toList(growable: false),
      'doctorNotes': item.doctorNotes,
      'referralNeeded': item.referralNeeded,
      'referralHospital': item.referralHospital,
      'referralSpecialist': item.referralSpecialist,
      'referralNotes': item.referralNotes,
      'createdAt': item.createdAt.toIso8601String(),
    };
  }

  MedicalReport _medicalReportFromMap(Map<String, dynamic> map) {
    final medicinesRaw = map['medicines'];
    final medicines = medicinesRaw is List
        ? medicinesRaw
            .map(
              (item) => item is Map<String, dynamic>
                  ? item
                  : Map<String, dynamic>.from(item as Map),
            )
            .map(
              (item) => MedicalReportMedicine(
                name: _readString(item['name']),
                quantity: _readString(item['quantity']),
                usage: _readString(item['usage']),
              ),
            )
            .toList(growable: false)
        : const <MedicalReportMedicine>[];

    return MedicalReport(
      id: _readString(map['id']),
      appointmentId: _readString(map['appointmentId']),
      employeeId: _readString(map['employeeId']),
      employeeName: _readString(map['employeeName']),
      employeeImageUrl: _readString(map['employeeImageUrl']),
      hospitalName: _readString(map['hospitalName']),
      consultantName: _readString(map['consultantName']),
      department: _readString(map['department']),
      appointmentDate: _readString(map['appointmentDate']),
      gender: _readString(map['gender']),
      age: _readString(map['age']),
      contactNo: _readString(map['contactNo']),
      cnic: _readString(map['cnic']),
      employeeNo: _readString(map['employeeNo']),
      designation: _readString(map['designation']),
      diagnosis: _readString(map['diagnosis']),
      medicines: medicines,
      doctorNotes: _readString(map['doctorNotes']),
      referralNeeded: _readBool(map['referralNeeded']),
      referralHospital: _readString(map['referralHospital']),
      referralSpecialist: _readString(map['referralSpecialist']),
      referralNotes: _readString(map['referralNotes']),
      createdAt: _readDateTime(map['createdAt']),
    );
  }

  Map<String, dynamic> _notificationToMap(AppNotification item) {
    return {
      'id': item.id,
      'userId': item.userId,
      'role': item.role,
      'title': item.title,
      'body': item.body,
      'type': item.type,
      'entityId': item.entityId,
      'isRead': item.isRead,
      'createdAt': item.createdAt.toIso8601String(),
    };
  }

  AppNotification _notificationFromMap(Map<String, dynamic> map) {
    return AppNotification(
      id: _readString(map['id']),
      userId: _readString(map['userId']),
      role: _readString(map['role']),
      title: _readString(map['title']),
      body: _readString(map['body']),
      type: _readString(map['type']),
      entityId: _readString(map['entityId']),
      isRead: _readBool(map['isRead']),
      createdAt: _readDateTime(map['createdAt']),
    );
  }

  ReferenceLetterStatus _referenceLetterStatusFromName(String value) {
    return ReferenceLetterStatus.values.firstWhere(
      (item) => item.name == value,
      orElse: () => ReferenceLetterStatus.pending,
    );
  }

  AppointmentStatus _appointmentStatusFromName(String value) {
    return AppointmentStatus.values.firstWhere(
      (item) => item.name == value,
      orElse: () => AppointmentStatus.pending,
    );
  }

  List<Map<String, dynamic>> _decodeMapList(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
  }

  String _readString(dynamic value) => value?.toString() ?? '';

  bool _readBool(dynamic value) {
    if (value is bool) return value;
    if (value is String) return value.toLowerCase() == 'true';
    return false;
  }

  DateTime _readDateTime(dynamic value) {
    final raw = _readString(value);
    return DateTime.tryParse(raw) ?? DateTime.fromMillisecondsSinceEpoch(0);
  }

  Future<void> _saveUsersToLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final allUsers = [
        ..._repository.employees,
        ..._repository.doctors,
      ].whereType<UserProfile>().toList();
      final encoded = allUsers.map((user) => user.toMap()).toList();
      await prefs.setString(_usersStorageKey, jsonEncode(encoded));
    } catch (_) {
      // Silent fail to avoid breaking app flow.
    }
  }

  Future<void> _restoreUsersFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_usersStorageKey);
      if (raw == null || raw.trim().isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          _repository.updateUser(UserProfile.fromMap(item));
        } else if (item is Map) {
          _repository.updateUser(
            UserProfile.fromMap(Map<String, dynamic>.from(item)),
          );
        }
      }
    } catch (_) {
      // Silent fail to avoid breaking app startup.
    }
  }

  Future<void> _saveDeletedStateToLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _deletedLettersStorageKey,
        jsonEncode(_deletedReferenceLetterIds.toList()),
      );
      await prefs.setString(
        _deletedAppointmentsStorageKey,
        jsonEncode(_deletedAppointmentIds.toList()),
      );
      await prefs.setString(
        _deletedReportsStorageKey,
        jsonEncode(_deletedReportIds.toList()),
      );
    } catch (_) {
      // Silent fail to avoid breaking app flow.
    }
  }

  Future<void> _restoreDeletedStateFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawLetters = prefs.getString(_deletedLettersStorageKey);
      final rawAppointments = prefs.getString(_deletedAppointmentsStorageKey);
      final rawReports = prefs.getString(_deletedReportsStorageKey);
      _deletedReferenceLetterIds
        ..clear()
        ..addAll(_decodeStringList(rawLetters));
      _deletedAppointmentIds
        ..clear()
        ..addAll(_decodeStringList(rawAppointments));
      _deletedReportIds
        ..clear()
        ..addAll(_decodeStringList(rawReports));
    } catch (_) {
      // Silent fail to avoid breaking app startup.
    }
  }

  List<String> _decodeStringList(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    return decoded.map((item) => item.toString()).toList();
  }
}