
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../app.dart';
import '../../core/utils/formatters.dart';
import '../../models/app_notification.dart';
import '../../models/appointment.dart';
import '../../models/medical_report.dart';
import '../../models/reference_letter.dart';
import '../../models/user_profile.dart';
import '../../services/reference_letter_pdf_service.dart';
import '../../services/report_pdf_service.dart';
import '../../state/app_controller.dart';
import 'employee_book_appointment_page.dart';
import 'employee_generate_reference_page.dart';
import 'employee_profile_page.dart';
import '../start/start_page.dart';

class EmployeeHomePage extends StatelessWidget {
  const EmployeeHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final user = app.currentUser;

    if (user == null) {
      return const StartPage();
    }

    final approvedLetters = app.myApprovedLetters.length;

    return DefaultTabController(
      length: 3,
      child: Builder(
        builder: (tabContext) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Employee Portal'),
              actions: [
                IconButton(
                  tooltip: 'Notifications',
                  onPressed: () {
                    DefaultTabController.of(tabContext).animateTo(1);
                  },
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Icons.notifications_none),
                      if (app.unreadCount > 0)
                        Positioned(
                          right: -6,
                          top: -6,
                          child: _NotificationCountBadge(count: app.unreadCount),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Profile',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const EmployeeProfilePage(),
                    ),
                  ),
                  icon: _CircularProfileAvatar(
                    name: user.name,
                    imageUrl: user.imageUrl,
                    radius: 15,
                    fontSize: 12,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const StartPage()),
                      (route) => false,
                    );

                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      app.logout();
                    });
                  },
                  icon: const Icon(Icons.logout),
                ),
              ],
              bottom: TabBar(
                tabs: [
                  const Tab(text: 'Dashboard'),
                  const Tab(text: 'Notifications'),
                  Tab(
                    child: _TabLabelWithBadge(
                      label: 'Reports',
                      count: app.unreadMedicalReportNotificationsCount,
                    ),
                  ),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _ProfileSummaryCard(
                      name: user.name,
                      subtitle: user.retiredEmployee
                          ? 'Retired Employee  ${user.employeeNo.isEmpty ? user.email : user.employeeNo}'
                          : 'Employee  ${user.email}',
                      imageUrl: user.imageUrl,
                    ),
                    const SizedBox(height: 14),
                    if (user.retiredEmployee) ...[
                      _buildRetiredEmployeeCard(context, user),
                      const SizedBox(height: 14),
                    ],
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Quick Summary',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 8),
                            Text('Reference letters: ${app.myLetters.length}'),
                            Text('Approved letters: $approvedLetters'),
                            Text('Appointments: ${app.myAppointments.length}'),
                            Text('Reports: ${app.myReports.length}'),
                            const SizedBox(height: 14),
                            FilledButton.icon(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const EmployeeGenerateReferencePage(),
                                ),
                              ),
                              icon: const Icon(Icons.qr_code),
                              label: const Text('Generate Reference Letter'),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const EmployeeBookAppointmentPage(),
                                ),
                              ),
                              icon: const Icon(Icons.calendar_month),
                              label: const Text('Book Appointment'),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: () => _showAppointmentsSheet(context, app),
                              icon: const Icon(Icons.view_list_outlined),
                              label: const Text('View My Appointments'),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const EmployeeProfilePage(),
                                ),
                              ),
                              icon: const Icon(Icons.person_outline),
                              label: const Text('Open Profile'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _SectionTitleWithBadge(
                      title: 'My Reference Letters',
                      count: app.unreadLetterNotificationsCount,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    if (app.myLetters.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('No reference letters found.'),
                        ),
                      )
                    else
                      ...app.myLetters.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: const Icon(Icons.description_outlined),
                                    title: Text('${item.hospitalName}  ${item.specialist}'),
                                    subtitle: Text(
                                      '${item.doctorName}  Created: ${formatReadable(item.createdAt)}${item.rejectionReason.isNotEmpty ? '  Reason: ${item.rejectionReason}' : ''}',
                                    ),
                                    isThreeLine: item.rejectionReason.isNotEmpty,
                                    trailing: _StatusChip(status: item.status),
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 10,
                                    children: [
                                      OutlinedButton.icon(
                                        onPressed: () => _showLetterDetails(context, item),
                                        icon: const Icon(Icons.visibility_outlined),
                                        label: const Text('View'),
                                      ),
                                      if (app.canEditReferenceLetter(item))
                                        FilledButton.icon(
                                          onPressed: () => _showEditLetterSheet(
                                            context,
                                            app,
                                            item,
                                          ),
                                          icon: const Icon(Icons.edit_outlined),
                                          label: const Text('Edit'),
                                        ),
                                      if (_canDeleteLetter(app, item))
                                        OutlinedButton.icon(
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: Colors.red,
                                          ),
                                          onPressed: () => _confirmDeleteLetter(
                                            context,
                                            app,
                                            item,
                                          ),
                                          icon: const Icon(Icons.delete_outline),
                                          label: const Text('Delete'),
                                        ),
                                      OutlinedButton.icon(
                                        onPressed: () async {
                                          await ReferenceLetterPdfService.printReferenceLetter(item);
                                        },
                                        icon: const Icon(Icons.picture_as_pdf),
                                        label: const Text('Download PDF'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 14),
                    _SectionTitleWithBadge(
                      title: 'My Appointments',
                      count: app.unreadAppointmentNotificationsCount,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    if (app.myAppointments.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('No appointments found.'),
                        ),
                      )
                    else
                      ...app.myAppointments.map(
                        (appointment) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _buildAppointmentCard(context, app, appointment),
                        ),
                      ),
                  ],
                ),
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: app.markNotificationsRead,
                        child: const Text('Mark all read'),
                      ),
                    ),
                    ...app.myNotifications.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: ListTile(
                            onTap: () => _handleNotificationTap(context, app, item),
                            leading: Icon(
                              item.isRead
                                  ? Icons.notifications_none
                                  : Icons.notifications_active,
                            ),
                            title: Text(item.title),
                            subtitle: Text(
                              '${item.body}  ${formatReadable(item.createdAt)}',
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            isThreeLine: true,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: app.myReports.isEmpty
                      ? const [
                          Card(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Text('No medical reports found.'),
                            ),
                          ),
                        ]
                      : app.myReports
                          .map(
                            (report) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        report.hospitalName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text('Consultant: ${report.consultantName}'),
                                      Text('Diagnosis: ${report.diagnosis}'),
                                      const SizedBox(height: 6),
                                      Text('Medicines: ${_medicalReportMedicinesText(report)}'),
                                      const SizedBox(height: 6),
                                      Text(
                                        report.referralNeeded
                                            ? 'Referral: ${report.referralHospital}  ${report.referralSpecialist} ${report.referralNotes}'.trim()
                                            : 'Referral: Not required',
                                      ),
                                      const SizedBox(height: 12),
                                      Wrap(
                                        spacing: 10,
                                        runSpacing: 10,
                                        children: [
                                          OutlinedButton.icon(
                                            onPressed: () => _showReportDetails(context, report),
                                            icon: const Icon(Icons.visibility_outlined),
                                            label: const Text('View'),
                                          ),
                                          OutlinedButton.icon(
                                            onPressed: () => ReportPdfService.printMedicalReport(report),
                                            icon: const Icon(Icons.picture_as_pdf),
                                            label: const Text('Download PDF'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRetiredEmployeeCard(BuildContext context, UserProfile user) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Retired Employee Details',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            _employeeInfoRow('Employee No', user.employeeNo),
            _employeeInfoRow('Designation', user.designation),
            _employeeInfoRow('Department', user.departmentName),
            _employeeInfoRow('Department Code', user.departmentCode),
            _employeeInfoRow('Date of Birth', user.dateOfBirth),
            _employeeInfoRow('Job Start Date', user.jobStartDate),
            _employeeInfoRow('Job End Date', user.jobEndDate),
            _employeeInfoRow('Job End Reason', user.jobEndReason),
            _employeeInfoRow('Active Flag', user.activeFlag),
          ],
        ),
      ),
    );
  }

  Widget _employeeInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black87, height: 1.4),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(text: value.isEmpty ? '-' : value),
          ],
        ),
      ),
    );
  }

  bool _canDeleteLetter(AppController app, ReferenceLetter item) {
    return app.canDeleteReferenceLetter(item) || app.canCancelReferenceLetter(item);
  }

  Widget _buildAppointmentCard(
    BuildContext context,
    AppController app,
    Appointment appointment, {
    BuildContext? sheetContext,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today_outlined),
              title: Text(appointment.doctorName),
              subtitle: Text(
                '${formatReadable(appointment.appointmentDateTime)}  ${appointment.status.name.toUpperCase()}',
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    if (sheetContext != null) {
                      Navigator.pop(sheetContext);
                      Future.microtask(() {
                        _showAppointmentDetails(context, appointment);
                      });
                      return;
                    }
                    _showAppointmentDetails(context, appointment);
                  },
                  icon: const Icon(Icons.visibility_outlined),
                  label: const Text('View'),
                ),
                if (app.canEditAppointment(appointment))
                  FilledButton.icon(
                    onPressed: () {
                      if (sheetContext != null) {
                        Navigator.pop(sheetContext);
                      }
                      Future.microtask(() {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EmployeeBookAppointmentPage(
                              appointment: appointment,
                            ),
                          ),
                        );
                      });
                    },
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAppointmentsSheet(BuildContext context, AppController app) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'My Appointments',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                if (app.myAppointments.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text('No appointments found.'),
                  )
                else
                  ...app.myAppointments.map(
                    (appointment) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _buildAppointmentCard(
                        context,
                        app,
                        appointment,
                        sheetContext: sheetContext,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleNotificationTap(
    BuildContext context,
    AppController app,
    AppNotification item,
  ) {
    if (!item.isRead) {
      app.markNotificationRead(item.id);
    }

    if (item.type.startsWith('reference_letter')) {
      final letter = app.referenceLetterById(item.entityId);
      if (letter != null) {
        _showLetterDetails(context, letter);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reference letter not found.')),
        );
      }
      return;
    }
    if (item.type.startsWith('appointment')) {
      final appointment = app.appointmentById(item.entityId);
      if (appointment != null) {
        _showAppointmentDetails(context, appointment);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Appointment not found.')),
        );
      }
      return;
    }
    if (item.type.startsWith('medical_report')) {
      MedicalReport? report;
      for (final current in app.myReports) {
        if (current.id == item.entityId) {
          report = current;
          break;
        }
      }
      if (report != null) {
        final foundReport = report;
        _showReportDetails(context, foundReport);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Medical report not found.')),
        );
      }
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No linked item found for this notification.')),
    );
  }

  void _showLetterDetails(BuildContext context, ReferenceLetter item) {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: Stack(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 1100,
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: _ReferenceLetterPreviewCard(letter: item),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAppointmentDetails(BuildContext context, Appointment appointment) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Appointment Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _infoRow('Doctor', appointment.doctorName),
              _infoRow('Date & Time', formatReadable(appointment.appointmentDateTime)),
              _infoRow('Status', appointment.status.name.toUpperCase()),
              if (appointment.declineReason.trim().isNotEmpty)
                _infoRow('Reason', appointment.declineReason),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showReportDetails(BuildContext context, MedicalReport report) {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: Stack(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 1100,
                maxHeight: MediaQuery.of(context).size.height * 0.92,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: _MedicalReportPreviewCard(report: report),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _medicalReportMedicinesText(MedicalReport report) {
    if (report.medicines.isEmpty) {
      return '-';
    }

    return report.medicines
        .map(
          (item) =>
              '${item.name.isEmpty ? '-' : item.name} (${item.quantity.isEmpty ? '-' : item.quantity}) - ${item.usage.isEmpty ? '-' : item.usage}',
        )
        .join(', ');
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black87, height: 1.4),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(text: value.isEmpty ? '-' : value),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteLetter(
    BuildContext context,
    AppController app,
    ReferenceLetter item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Reference Letter'),
        content: Text(
          'Are you sure you want to delete reference letter ${item.id}? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes, Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      _handleDeleteLetter(context, app, item);
    }
  }

  void _handleDeleteLetter(
    BuildContext context,
    AppController app,
    ReferenceLetter item,
  ) {
    final result = app.deleteReferenceLetter(letterId: item.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message)),
    );
  }

  void _showEditLetterSheet(
    BuildContext context,
    AppController app,
    ReferenceLetter item,
  ) {
    final relationController = TextEditingController(text: item.relation);
    final ageController = TextEditingController(text: item.age);
    final designationController = TextEditingController(text: item.designation);
    final bpsController = TextEditingController(text: item.bps);
    final departmentController = TextEditingController(text: item.department);
    final personnelNoController = TextEditingController(text: item.personnelNo);
    final cnicController = TextEditingController(text: item.cnic);
    final patientTypeController = TextEditingController(text: item.patientType);
    final sufferingFromController = TextEditingController(text: item.sufferingFrom);
    final referredForController = TextEditingController(text: item.referredFor);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Edit Reference Letter',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  _buildField(controller: relationController, label: 'Relation'),
                  _buildField(controller: ageController, label: 'Age'),
                  _buildField(controller: designationController, label: 'Designation'),
                  _buildField(controller: bpsController, label: 'BPS'),
                  _buildField(controller: departmentController, label: 'Department'),
                  _buildField(controller: personnelNoController, label: 'Personnel No'),
                  _buildField(controller: cnicController, label: 'CNIC'),
                  _buildField(controller: patientTypeController, label: 'Patient Type'),
                  _buildField(
                    controller: sufferingFromController,
                    label: 'Suffering From',
                    maxLines: 2,
                  ),
                  _buildField(
                    controller: referredForController,
                    label: 'Referred For',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        final result = app.updateReferenceLetter(
                          letterId: item.id,
                          relation: relationController.text.trim(),
                          age: ageController.text.trim(),
                          designation: designationController.text.trim(),
                          bps: bpsController.text.trim(),
                          department: departmentController.text.trim(),
                          personnelNo: personnelNoController.text.trim(),
                          cnic: cnicController.text.trim(),
                          patientType: patientTypeController.text.trim(),
                          sufferingFrom: sufferingFromController.text.trim(),
                          referredFor: referredForController.text.trim(),
                        );
                        Navigator.pop(sheetContext);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(result.message)),
                        );
                      },
                      child: const Text('Update Reference Letter'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}



class _CircularProfileAvatar extends StatelessWidget {
  final String name;
  final String imageUrl;
  final double radius;
  final double fontSize;

  const _CircularProfileAvatar({
    required this.name,
    required this.imageUrl,
    required this.radius,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final memoryBytes = _decodeBase64Image(imageUrl);

    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFEAF5FF),
      backgroundImage: memoryBytes != null
          ? MemoryImage(memoryBytes)
          : (imageUrl.trim().isNotEmpty ? NetworkImage(imageUrl.trim()) : null)
              as ImageProvider<Object>?,
      child: imageUrl.trim().isEmpty
          ? Text(
              name.isNotEmpty ? name[0].toUpperCase() : 'E',
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
              ),
            )
          : null,
    );
  }
}

class _ProfileSummaryCard extends StatelessWidget {
  final String name;
  final String subtitle;
  final String imageUrl;

  const _ProfileSummaryCard({
    required this.name,
    required this.subtitle,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            _CircularProfileAvatar(
              name: name,
              imageUrl: imageUrl,
              radius: 26,
              fontSize: 18,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(subtitle),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Uint8List? _decodeBase64Image(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;
  if (!trimmed.startsWith('data:image')) return null;

  final commaIndex = trimmed.indexOf(',');
  if (commaIndex == -1) return null;

  try {
    return base64Decode(trimmed.substring(commaIndex + 1));
  } catch (_) {
    return null;
  }
}

class _MedicalReportPreviewCard extends StatelessWidget {
  final MedicalReport report;

  const _MedicalReportPreviewCard({required this.report});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.blueGrey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      'assets/images/pqa_logo.png',
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Center(
                        child: Text(
                          'PQA',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.hospitalName,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Professional Medical Report',
                        style: TextStyle(fontSize: 10, color: Colors.black54),
                      ),
                      const SizedBox(height: 4),
                      Text('Consultant: ${_safeValue(report.consultantName)}', style: const TextStyle(fontSize: 12)),
                      Text('Department: ${_safeValue(report.department)}', style: const TextStyle(fontSize: 12)),
                      Text('Date: ${_safeValue(report.appointmentDate)}', style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                _MedicalReportPhotoBox(
                  imageUrl: report.employeeImageUrl,
                  employeeName: report.employeeName,
                ),
              ],
            ),
            const SizedBox(height: 10),
            _medicalSectionHeader('Patient Information'),
            const SizedBox(height: 8),
            _twoColumnInfoRow(
              _infoChip('Patient Name', report.employeeName),
              _infoChip('Employee No', report.employeeNo),
            ),
            const SizedBox(height: 6),
            _twoColumnInfoRow(
              _infoChip('Designation', report.designation),
              _infoChip('Gender', report.gender),
            ),
            const SizedBox(height: 6),
            _twoColumnInfoRow(
              _infoChip('Age', report.age),
              _infoChip('Contact', report.contactNo),
            ),
            const SizedBox(height: 6),
            _twoColumnInfoRow(
              _infoChip('CNIC', report.cnic),
              const SizedBox.shrink(),
            ),
            const SizedBox(height: 10),
            _medicalSectionHeader('Clinical Summary'),
            const SizedBox(height: 8),
            _twoColumnInfoRow(
              _detailCard('Presenting Complaints', _extractStructuredSection(report.doctorNotes, 'Presenting Complaints')),
              _detailCard('Clinical Findings', _extractStructuredSection(report.doctorNotes, 'Clinical Findings')),
            ),
            const SizedBox(height: 6),
            _twoColumnInfoRow(
              _detailCard('Diagnosis', report.diagnosis),
              _detailCard('Investigations', _extractStructuredSection(report.doctorNotes, 'Investigations')),
            ),
            const SizedBox(height: 6),
            _twoColumnInfoRow(
              _detailCard('Treatment Plan', _extractStructuredSection(report.doctorNotes, 'Treatment Plan')),
              _detailCard('Doctor Notes', _extractStructuredSection(report.doctorNotes, 'Doctor Notes', fallbackToRaw: true)),
            ),
            const SizedBox(height: 6),
            _twoColumnInfoRow(
              _detailCard('Advice', _extractStructuredSection(report.doctorNotes, 'Advice')),
              _detailCard('Follow Up', _extractStructuredSection(report.doctorNotes, 'Follow Up')),
            ),
            const SizedBox(height: 6),
            _twoColumnInfoRow(
              _detailCard('Work Status', _extractStructuredSection(report.doctorNotes, 'Work Status')),
              const SizedBox.shrink(),
            ),
            const SizedBox(height: 10),
            _medicalSectionHeader('Medicines'),
            const SizedBox(height: 8),
            _buildMedicinesTable(report),
            if (report.referralNeeded || report.hasReferralDetails) ...[
              const SizedBox(height: 10),
              _medicalSectionHeader('Referral Details'),
              const SizedBox(height: 8),
              _detailStack('Referral Hospital', report.referralHospital),
              const SizedBox(height: 4),
              _detailStack('Referral Specialist', report.referralSpecialist),
              const SizedBox(height: 4),
              _detailStack('Referral Notes', report.referralNotes),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => ReportPdfService.printMedicalReport(report),
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text('Download PDF'),
                  ),
                ),
                const SizedBox(width: 10),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _medicalSectionHeader(String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F3FF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _twoColumnInfoRow(Widget left, Widget right) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 8),
        Expanded(child: right),
      ],
    );
  }

  Widget _infoChip(String label, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black87, fontSize: 12),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(text: _safeValue(value)),
          ],
        ),
      ),
    );
  }

  Widget _detailCard(String label, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          const SizedBox(height: 2),
          Text(_safeValue(value), style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }

  Widget _detailStack(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
        const SizedBox(height: 2),
        Text(_safeValue(value), style: const TextStyle(fontSize: 11)),
      ],
    );
  }

  Widget _buildMedicinesTable(MedicalReport report) {
    final meds = report.cleanedMedicines;
    if (meds.isEmpty) {
      return const Text('No medicines added.');
    }
    return Table(
      border: TableBorder.all(color: Colors.grey.shade300, width: 0.8),
      columnWidths: const {
        0: FlexColumnWidth(4),
        1: FlexColumnWidth(2),
        2: FlexColumnWidth(3),
        3: FlexColumnWidth(2),
      },
      children: [
        const TableRow(
          decoration: BoxDecoration(color: Color(0xFFE8F3FF)),
          children: [
            _MedicineTableCell('Medicine', isHeader: true),
            _MedicineTableCell('Dose', isHeader: true),
            _MedicineTableCell('Frequency', isHeader: true),
            _MedicineTableCell('Days', isHeader: true),
          ],
        ),
        ...meds.map((item) {
          final parts = _splitUsageAndDays(item.usage);
          return TableRow(
            children: [
              _MedicineTableCell(_safeValue(item.name)),
              _MedicineTableCell(_safeValue(item.quantity)),
              _MedicineTableCell(_safeValue(parts['frequency'] ?? '')),
              _MedicineTableCell(_safeValue(parts['days'] ?? '')),
            ],
          );
        }),
      ],
    );
  }

  static Map<String, String> _splitUsageAndDays(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return {'frequency': '', 'days': ''};
    }
    final parts = trimmed.split('|').map((part) => part.trim()).toList();
    if (parts.length >= 2) {
      return {'frequency': parts[0], 'days': parts[1]};
    }
    return {'frequency': trimmed, 'days': ''};
  }

  static const List<String> _structuredNoteLabels = [
    'Presenting Complaints',
    'Clinical Findings',
    'Investigations',
    'Treatment Plan',
    'Doctor Notes',
    'Advice',
    'Follow Up',
    'Work Status',
  ];

  static String _extractStructuredSection(String raw, String title, {bool fallbackToRaw = false}) {
    final source = raw.trim();
    if (source.isEmpty) return '';
    final marker = '$title:\n';
    final start = source.indexOf(marker);
    if (start == -1) {
      return fallbackToRaw ? source : '';
    }
    final contentStart = start + marker.length;
    var nextIndex = source.length;
    for (final label in _structuredNoteLabels) {
      if (label == title) continue;
      final candidate = source.indexOf('\n\n$label:\n', contentStart);
      if (candidate != -1 && candidate < nextIndex) {
        nextIndex = candidate;
      }
    }
    return source.substring(contentStart, nextIndex).trim();
  }

  static String _safeValue(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? '-' : trimmed;
  }
}

class _MedicalReportPhotoBox extends StatelessWidget {
  final String imageUrl;
  final String employeeName;

  const _MedicalReportPhotoBox({
    required this.imageUrl,
    required this.employeeName,
  });

  @override
  Widget build(BuildContext context) {
    final trimmedImage = imageUrl.trim();
    final memoryBytes = _decodeBase64Image(trimmedImage);
    final hasNetworkImage =
        trimmedImage.isNotEmpty &&
        (trimmedImage.startsWith('http://') ||
            trimmedImage.startsWith('https://'));
    final initial = employeeName.trim().isEmpty
        ? 'E'
        : employeeName.trim()[0].toUpperCase();

    return Container(
      width: 56,
      height: 68,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: memoryBytes != null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.memory(
                memoryBytes,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Center(
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            )
          : hasNetworkImage
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    trimmedImage,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Center(
                      child: Text(
                        initial,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                )
              : Center(
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
    );
  }
}

class _MedicineTableCell extends StatelessWidget {
  final String text;
  final bool isHeader;

  const _MedicineTableCell(this.text, {this.isHeader = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      child: Text(
        text,
        style: TextStyle(
          fontSize: isHeader ? 11 : 10.5,
          fontWeight: isHeader ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
    );
  }
}

class _NotificationCountBadge extends StatelessWidget {
  final int count;

  const _NotificationCountBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    final display = count > 99 ? '99+' : '$count';
    final isCompact = display.length == 1;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 0 : 4,
        vertical: 0,
      ),
      constraints: BoxConstraints(
        minWidth: isCompact ? 16 : 18,
        minHeight: 16,
      ),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(999),
      ),
      alignment: Alignment.center,
      child: Text(
        display,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
    );
  }
}

class _TabLabelWithBadge extends StatelessWidget {
  final String label;
  final int count;

  const _TabLabelWithBadge({required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: EdgeInsets.only(right: count > 0 ? 12 : 0),
          child: Text(label),
        ),
        if (count > 0)
          Positioned(
            right: 0,
            top: -8,
            child: _NotificationCountBadge(count: count),
          ),
      ],
    );
  }
}

class _SectionTitleWithBadge extends StatelessWidget {
  final String title;
  final int count;
  final TextStyle? style;

  const _SectionTitleWithBadge({
    required this.title,
    required this.count,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: style)),
        if (count > 0) _NotificationCountBadge(count: count),
      ],
    );
  }
}

class _ReferenceLetterPreviewCard extends StatelessWidget {
  final ReferenceLetter letter;

  const _ReferenceLetterPreviewCard({required this.letter});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: const [
                      Text(
                        '( I.R & WELFARE DEPARTMENT )',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'REFERENCE LETTER',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      letter.id,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text('${letter.createdAt.day}-${letter.createdAt.month}-${letter.createdAt.year}'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              letter.hospitalName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                letter.patientType.trim().isEmpty ? 'RETIRED' : letter.patientType,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 20,
              runSpacing: 12,
              children: [
                Text('Name: ${letter.employeeName}'),
                Text('Age: ${letter.age}'),
                Text('Relation: ${letter.relation}'),
                Text('Designation: ${letter.designation}'),
                Text('BPS: ${letter.bps}'),
                Text('Department: ${letter.department}'),
                Text('Personnel No: ${letter.personnelNo}'),
                Text('CNIC: ${letter.cnic}'),
                Text('Doctor: ${letter.doctorName}'),
                Text('Status: ${letter.status.name.toUpperCase()}'),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              'Suffering From: ${letter.sufferingFrom.trim().isEmpty ? '________________' : letter.sufferingFrom}',
            ),
            const SizedBox(height: 18),
            Text(
              'The patient is being referred to you for ${letter.referredFor.trim().isEmpty ? letter.specialist : letter.referredFor}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 18),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      SizedBox(height: 18),
                      Text('Entitlement for admission'),
                      SizedBox(height: 28),
                      Text('______________________________'),
                      SizedBox(height: 8),
                      Text('Signature of the Patient/Employee'),
                      SizedBox(height: 18),
                      Text('Date ___________________________'),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Column(
                  children: [
                    Container(
                      width: 110,
                      height: 110,
                      color: Colors.white,
                      child: QrImageView(
                        data: letter.qrPayload,
                        size: 110,
                        backgroundColor: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: 110,
                      height: 120,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black26),
                      ),
                      child: () {
                        final imageBytes = _decodeBase64Image(letter.employeePhotoUrl);
                        final trimmedImage = letter.employeePhotoUrl.trim();
                        final hasNetworkImage =
                            trimmedImage.startsWith('http://') ||
                            trimmedImage.startsWith('https://');

                        if (imageBytes != null) {
                          return ClipRRect(
                            child: Image.memory(
                              imageBytes,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(Icons.person, size: 48),
                            ),
                          );
                        }

                        if (hasNetworkImage) {
                          return ClipRRect(
                            child: Image.network(
                              trimmedImage,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(Icons.person, size: 48),
                            ),
                          );
                        }

                        return const Icon(Icons.person, size: 48);
                      }(),
                    ),
                  ],
                ),
              ],
            ),
            if (letter.status == ReferenceLetterStatus.approved) ...[
              const SizedBox(height: 12),
              const Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: _StatusImageStamp(assetPath: 'assets/images/approved_stamp.png'),
                ),
              ),
            ],
            if (letter.status == ReferenceLetterStatus.rejected) ...[
              const SizedBox(height: 12),
              const Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: _StatusImageStamp(assetPath: 'assets/images/rejected_stamp.png'),
                ),
              ),
            ],
            if (letter.status == ReferenceLetterStatus.cancelled) ...[
              const SizedBox(height: 12),
              const Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: _StatusImageStamp(assetPath: 'assets/images/cancelled_stamp.png'),
                ),
              ),
            ],
            const SizedBox(height: 16),
            const Text(
              'INSTRUCTION TO HOSPITALS / SPECIALISTS / LAB / X-RAYS',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                decoration: TextDecoration.underline,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              '*The above filled in columns must be verified with employee identity card and medical card before treatment/admission.',
            ),
            if (letter.rejectionReason.trim().isNotEmpty) ...[
              const SizedBox(height: 18),
              Text(
                'Reason: ${letter.rejectionReason}',
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusImageStamp extends StatelessWidget {
  final String assetPath;

  const _StatusImageStamp({required this.assetPath});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: 120,
      fit: BoxFit.contain,
    );
  }
}

class _StatusChip extends StatelessWidget {
  final ReferenceLetterStatus status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;

    switch (status) {
      case ReferenceLetterStatus.approved:
        backgroundColor = Colors.green.shade100;
        textColor = Colors.green.shade800;
        break;
      case ReferenceLetterStatus.rejected:
        backgroundColor = Colors.red.shade100;
        textColor = Colors.red.shade800;
        break;
      case ReferenceLetterStatus.pending:
        backgroundColor = Colors.orange.shade100;
        textColor = Colors.orange.shade800;
        break;
      case ReferenceLetterStatus.cancelled:
        backgroundColor = Colors.grey.shade300;
        textColor = Colors.grey.shade800;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.name.toUpperCase(),
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    );
  }
}