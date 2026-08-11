
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../app.dart';
import '../../core/utils/formatters.dart';
import '../../models/app_notification.dart';
import '../../models/appointment.dart';
import '../../models/reference_letter.dart';
import '../../models/user_profile.dart';
import '../../services/reference_letter_pdf_service.dart';
import '../../state/app_controller.dart';
import '../start/start_page.dart';
import 'doctor_profile_page.dart';
import 'doctor_report_page.dart';

class DoctorHomePage extends StatelessWidget {
  final UserProfile user;

  const DoctorHomePage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final currentUser = app.currentUser ?? user;

    return DefaultTabController(
      length: 4,
      child: Builder(
        builder: (tabContext) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Doctor Portal'),
              actions: [
                IconButton(
                  tooltip: 'Notifications',
                  onPressed: () {
                    DefaultTabController.of(tabContext).animateTo(3);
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
                  onPressed: () => _openProfile(context),
                  icon: _DoctorCircularAvatar(
                    name: currentUser.name,
                    imageUrl: currentUser.imageUrl,
                    radius: 15,
                    fontSize: 12,
                  ),
                ),
                IconButton(
                  tooltip: 'Logout',
                  onPressed: () => _logout(context),
                  icon: const Icon(Icons.logout),
                ),
              ],
              bottom: TabBar(
                isScrollable: true,
                tabs: [
                  const Tab(text: 'Dashboard'),
                  Tab(
                    child: _TabLabelWithBadge(
                      label: 'Letters',
                      count: app.unreadLetterNotificationsCount,
                    ),
                  ),
                  Tab(
                    child: _TabLabelWithBadge(
                      label: 'Appointments',
                      count: app.unreadAppointmentNotificationsCount,
                    ),
                  ),
                  const Tab(text: 'Notifications'),
                ],
              ),
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => _openProfile(context),
              icon: const Icon(Icons.person),
              label: const Text('Profile'),
            ),
            body: TabBarView(
              children: [
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _DoctorProfileSummaryCard(
                      name: currentUser.name,
                      subtitle: '${currentUser.specialist} • ${currentUser.email}',
                      imageUrl: currentUser.imageUrl,
                    ),
                    const SizedBox(height: 14),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Doctor Summary',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 8),
                            Text('Hospital ID: ${currentUser.hospitalId}'),
                            Text(
                              'Working hours: ${format12Hour(currentUser.startHour)} to ${format12Hour(currentUser.endHour)}',
                            ),
                            Text(
                              'Pending letters: ${app.myLetters.where((item) => item.status == ReferenceLetterStatus.pending).length}',
                            ),
                            Text(
                              'Pending appointments: ${app.myAppointments.where((item) => item.status == AppointmentStatus.pending).length}',
                            ),
                            Text('Completed reports: ${app.myReports.length}'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: app.myLetters.isEmpty
                      ? const [
                          Card(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Text('No reference letters found.'),
                            ),
                          ),
                        ]
                      : app.myLetters.map((letter) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${letter.employeeName} • ${letter.specialist}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text('Hospital: ${letter.hospitalName}'),
                                    Text(
                                      'Created: ${formatReadable(letter.createdAt)}',
                                    ),
                                    const SizedBox(height: 6),
                                    _StatusChip(
                                      status: letter.status.name.toUpperCase(),
                                    ),
                                    if (letter.rejectionReason.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Text('Reason: ${letter.rejectionReason}'),
                                    ],
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 10,
                                      runSpacing: 10,
                                      children: [
                                        OutlinedButton.icon(
                                          onPressed: () => _showLetterDetails(context, letter),
                                          icon: const Icon(Icons.visibility_outlined),
                                          label: const Text('View'),
                                        ),
                                        OutlinedButton.icon(
                                          onPressed: () async {
                                            await ReferenceLetterPdfService.printReferenceLetter(letter);
                                          },
                                          icon: const Icon(Icons.picture_as_pdf),
                                          label: const Text('PDF'),
                                        ),
                                        if (letter.status == ReferenceLetterStatus.pending)
                                          FilledButton(
                                            onPressed: () => app.reviewReferenceLetter(
                                              letterId: letter.id,
                                              approve: true,
                                            ),
                                            child: const Text('Approve'),
                                          ),
                                        if (letter.status == ReferenceLetterStatus.pending)
                                          OutlinedButton(
                                            onPressed: () => _rejectLetter(context, letter.id),
                                            child: const Text('Reject'),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                ),
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: app.myAppointments.isEmpty
                      ? const [
                          Card(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Text('No appointments found.'),
                            ),
                          ),
                        ]
                      : app.myAppointments.map((appointment) {
                          final existingReport = app.reportByAppointmentId(appointment.id);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      appointment.employeeName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(formatReadable(appointment.appointmentDateTime)),
                                    const SizedBox(height: 6),
                                    _StatusChip(
                                      status: appointment.status.name.toUpperCase(),
                                    ),
                                    if (appointment.declineReason.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Text('Reason: ${appointment.declineReason}'),
                                    ],
                                    const SizedBox(height: 12),
                                    if (appointment.status == AppointmentStatus.pending)
                                      Row(
                                        children: [
                                          Expanded(
                                            child: FilledButton(
                                              onPressed: () => app.respondAppointment(
                                                appointmentId: appointment.id,
                                                accept: true,
                                              ),
                                              child: const Text('Accept'),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: OutlinedButton(
                                              onPressed: () => _declineAppointment(
                                                context,
                                                appointment.id,
                                              ),
                                              child: const Text('Decline'),
                                            ),
                                          ),
                                        ],
                                      ),
                                    if (appointment.status == AppointmentStatus.accepted ||
                                        appointment.status == AppointmentStatus.completed) ...[
                                      FilledButton.tonal(
                                        onPressed: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => DoctorReportPage(
                                              appointmentId: appointment.id,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          existingReport == null
                                              ? 'Create Medical Report'
                                              : 'Edit Medical Report',
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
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
                              '${item.body} • ${formatReadable(item.createdAt)}',
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            isThreeLine: true,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openProfile(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const DoctorProfilePage(),
      ),
    );
  }

  void _logout(BuildContext context) {
    final app = AppScope.of(context);

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const StartPage()),
      (route) => false,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      app.logout();
    });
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
        _showAppointmentDetails(context, app, appointment);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Appointment not found.')),
        );
      }
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No linked item found for this notification.')),
    );
  }

  void _showLetterDetails(BuildContext context, ReferenceLetter letter) {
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
                child: _ReferenceLetterPreviewCard(letter: letter),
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

  void _showAppointmentDetails(
    BuildContext context,
    AppController app,
    Appointment appointment,
  ) {
    final existingReport = app.reportByAppointmentId(appointment.id);
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Appointment Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _detailRow('Employee', appointment.employeeName),
              _detailRow('Doctor', appointment.doctorName),
              _detailRow(
                'Date & Time',
                formatReadable(appointment.appointmentDateTime),
              ),
              _detailRow('Status', appointment.status.name.toUpperCase()),
              if (appointment.declineReason.trim().isNotEmpty)
                _detailRow('Reason', appointment.declineReason),
            ],
          ),
        ),
        actions: [
          if (appointment.status == AppointmentStatus.pending)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _declineAppointment(context, appointment.id);
              },
              child: const Text('Decline'),
            ),
          if (appointment.status == AppointmentStatus.pending)
            FilledButton(
              onPressed: () {
                app.respondAppointment(
                  appointmentId: appointment.id,
                  accept: true,
                );
                Navigator.pop(context);
              },
              child: const Text('Accept'),
            ),
          if (appointment.status == AppointmentStatus.accepted ||
              appointment.status == AppointmentStatus.completed)
            FilledButton.tonal(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DoctorReportPage(
                      appointmentId: appointment.id,
                    ),
                  ),
                );
              },
              child: Text(
                existingReport == null
                    ? 'Create Medical Report'
                    : 'Edit Medical Report',
              ),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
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

  void _rejectLetter(BuildContext context, String letterId) {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reject Reference Letter'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Reason',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              AppScope.of(context).reviewReferenceLetter(
                letterId: letterId,
                approve: false,
                reason: controller.text.trim(),
              );
              Navigator.pop(context);
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  void _declineAppointment(BuildContext context, String appointmentId) {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Decline Appointment'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Reason',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              AppScope.of(context).respondAppointment(
                appointmentId: appointmentId,
                accept: false,
                reason: controller.text.trim(),
              );
              Navigator.pop(context);
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }
}

class _DoctorCircularAvatar extends StatelessWidget {
  final String name;
  final String imageUrl;
  final double radius;
  final double fontSize;

  const _DoctorCircularAvatar({
    required this.name,
    required this.imageUrl,
    required this.radius,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final memoryBytes = _decodeBase64Image(imageUrl);
    final trimmed = imageUrl.trim();

    ImageProvider<Object>? provider;
    if (memoryBytes != null) {
      provider = MemoryImage(memoryBytes);
    } else if (trimmed.isNotEmpty) {
      provider = NetworkImage(trimmed);
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFEAF5FF),
      backgroundImage: provider,
      child: provider == null
          ? Text(
              name.isNotEmpty ? name[0].toUpperCase() : 'D',
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
              ),
            )
          : null,
    );
  }
}

class _DoctorProfileSummaryCard extends StatelessWidget {
  final String name;
  final String subtitle;
  final String imageUrl;

  const _DoctorProfileSummaryCard({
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
            _DoctorCircularAvatar(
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

class _ReferenceLetterPreviewCard extends StatelessWidget {
  final ReferenceLetter letter;

  const _ReferenceLetterPreviewCard({required this.letter});

  Widget _buildEmployeePhoto(String imageSource) {
    final trimmed = imageSource.trim();
    final memoryBytes = _decodeBase64Image(trimmed);

    if (memoryBytes != null) {
      return Image.memory(
        memoryBytes,
        fit: BoxFit.cover,
        width: 110,
        height: 120,
        errorBuilder: (_, __, ___) => const Icon(Icons.person, size: 48),
      );
    }

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return Image.network(
        trimmed,
        fit: BoxFit.cover,
        width: 110,
        height: 120,
        errorBuilder: (_, __, ___) => const Icon(Icons.person, size: 48),
      );
    }

    return const Icon(Icons.person, size: 48);
  }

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
                    Text(
                      '${letter.createdAt.day}-${letter.createdAt.month}-${letter.createdAt.year}',
                    ),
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
                      child: _buildEmployeePhoto(letter.employeePhotoUrl),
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
                  child: _LetterStatusImage(
                    assetPath: 'assets/images/approved_stamp.png',
                  ),
                ),
              ),
            ],
            if (letter.status == ReferenceLetterStatus.rejected) ...[
              const SizedBox(height: 12),
              const Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: _LetterStatusImage(
                    assetPath: 'assets/images/rejected_stamp.png',
                  ),
                ),
              ),
            ],
            if (letter.status == ReferenceLetterStatus.cancelled) ...[
              const SizedBox(height: 12),
              const Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: _LetterStatusImage(
                    assetPath: 'assets/images/cancelled_stamp.png',
                  ),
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

class _LetterStatusImage extends StatelessWidget {
  final String assetPath;

  const _LetterStatusImage({required this.assetPath});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: 130,
      height: 85,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) {
        return const Text(
          'Stamp image not found',
          style: TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.bold,
          ),
        );
      },
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final normalized = status.toLowerCase();
    Color backgroundColor;
    Color textColor;

    if (normalized == 'approved' ||
        normalized == 'accepted' ||
        normalized == 'completed') {
      backgroundColor = Colors.green.shade100;
      textColor = Colors.green.shade800;
    } else if (normalized == 'rejected' || normalized == 'declined') {
      backgroundColor = Colors.red.shade100;
      textColor = Colors.red.shade800;
    } else if (normalized == 'cancelled') {
      backgroundColor = Colors.grey.shade300;
      textColor = Colors.grey.shade800;
    } else {
      backgroundColor = Colors.orange.shade100;
      textColor = Colors.orange.shade800;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    );
  }
}
