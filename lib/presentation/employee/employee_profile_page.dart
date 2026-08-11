
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../app.dart';
import '../../core/widgets/info_box.dart';

class EmployeeProfilePage extends StatefulWidget {
  const EmployeeProfilePage({super.key});

  @override
  State<EmployeeProfilePage> createState() => _EmployeeProfilePageState();
}

class _EmployeeProfilePageState extends State<EmployeeProfilePage> {
  final ImagePicker _imagePicker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final user = app.currentUser!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Profile'),
        actions: [
          IconButton(
            onPressed: () => _editProfile(context),
            icon: const Icon(Icons.edit),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GestureDetector(
            onTap: () => _editProfile(context),
            child: _ProfileHeaderCard(
              name: user.name,
              subtitle: user.retiredEmployee
                  ? 'Retired Employee • ${user.employeeNo.isEmpty ? user.email : user.employeeNo}'
                  : user.email,
              imageValue: user.imageUrl,
            ),
          ),
          const SizedBox(height: 14),
          InfoBox(
            icon: Icons.badge_outlined,
            label: 'Employee No',
            value: user.employeeNo,
          ),
          const SizedBox(height: 10),
          InfoBox(
            icon: Icons.email_outlined,
            label: 'Email',
            value: user.email,
          ),
          const SizedBox(height: 10),
          InfoBox(
            icon: Icons.phone,
            label: 'Phone',
            value: user.phone,
          ),
          const SizedBox(height: 10),
          InfoBox(
            icon: Icons.verified_user,
            label: 'Status',
            value: user.employeeStatus,
          ),
          const SizedBox(height: 10),
          InfoBox(
            icon: Icons.work_outline,
            label: 'Designation',
            value: user.designation,
          ),
          const SizedBox(height: 10),
          InfoBox(
            icon: Icons.apartment_outlined,
            label: 'Department',
            value: user.departmentName,
          ),
          const SizedBox(height: 10),
          InfoBox(
            icon: Icons.qr_code_2_outlined,
            label: 'Department Code',
            value: user.departmentCode,
          ),
          const SizedBox(height: 10),
          InfoBox(
            icon: Icons.cake_outlined,
            label: 'Date of Birth',
            value: user.dateOfBirth,
          ),
          const SizedBox(height: 10),
          InfoBox(
            icon: Icons.event_available_outlined,
            label: 'Job Start Date',
            value: user.jobStartDate,
          ),
          const SizedBox(height: 10),
          InfoBox(
            icon: Icons.event_busy_outlined,
            label: 'Job End Date',
            value: user.jobEndDate,
          ),
          const SizedBox(height: 10),
          InfoBox(
            icon: Icons.description_outlined,
            label: 'Job End Reason',
            value: user.jobEndReason,
          ),
          const SizedBox(height: 10),
          InfoBox(
            icon: Icons.flag_outlined,
            label: 'Active Flag',
            value: user.activeFlag,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _editProfile(context),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit Basic Profile'),
          ),
        ],
      ),
    );
  }

  Future<void> _editProfile(BuildContext context) async {
    final app = AppScope.of(context);
    final user = app.currentUser!;

    final nameController = TextEditingController(text: user.name);
    final emailController = TextEditingController(text: user.email);
    final phoneController = TextEditingController(text: user.phone);
    final imageUrlController = TextEditingController(text: user.imageUrl);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          final previewImage = imageUrlController.text.trim().isNotEmpty
              ? imageUrlController.text.trim()
              : user.imageUrl;

          Future<void> pickFromGallery() async {
            final pickedImage = await _imagePicker.pickImage(
              source: ImageSource.gallery,
              imageQuality: 65,
              maxWidth: 512,
              maxHeight: 512,
            );

            if (pickedImage == null) return;

            final bytes = await pickedImage.readAsBytes();
            final base64Image = 'data:image/jpeg;base64,${base64Encode(bytes)}';

            imageUrlController.text = base64Image;
            setDialogState(() {});
          }

          return AlertDialog(
            title: const Text('Edit Employee Profile'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: _EditableProfileAvatar(
                      name: user.name,
                      imageValue: previewImage,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Aap image URL paste kar sakte hain ya mobile gallery se photo select kar sakte hain.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: pickFromGallery,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Browse from Gallery'),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Name'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Phone'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: imageUrlController,
                    onChanged: (_) => setDialogState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Image URL (Optional)',
                      suffixIcon: imageUrlController.text.trim().isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear',
                              onPressed: () {
                                imageUrlController.clear();
                                setDialogState(() {});
                              },
                              icon: const Icon(Icons.close),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 12),
                  const Text(
                    'Retired Employee Details',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _detailRow('Employee No', user.employeeNo),
                  _detailRow('Status', user.employeeStatus),
                  _detailRow('Designation', user.designation),
                  _detailRow('Department', user.departmentName),
                  _detailRow('Department Code', user.departmentCode),
                  _detailRow('Date of Birth', user.dateOfBirth),
                  _detailRow('Job Start Date', user.jobStartDate),
                  _detailRow('Job End Date', user.jobEndDate),
                  _detailRow('Job End Reason', user.jobEndReason),
                  _detailRow('Active Flag', user.activeFlag),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  final updatedImageUrl = imageUrlController.text.trim().isNotEmpty
                      ? imageUrlController.text.trim()
                      : user.imageUrl;

                  app.updateCurrentUser(
                    name: nameController.text.trim(),
                    email: emailController.text.trim(),
                    phone: phoneController.text.trim(),
                    imageUrl: updatedImageUrl,
                  );

                  Navigator.pop(dialogContext);
                  setState(() {});
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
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
}

class _ProfileHeaderCard extends StatelessWidget {
  final String name;
  final String subtitle;
  final String imageValue;

  const _ProfileHeaderCard({
    required this.name,
    required this.subtitle,
    required this.imageValue,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            _EditableProfileAvatar(name: name, imageValue: imageValue, radius: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 18,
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

class _EditableProfileAvatar extends StatelessWidget {
  final String name;
  final String imageValue;
  final double radius;

  const _EditableProfileAvatar({
    required this.name,
    required this.imageValue,
    this.radius = 36,
  });

  @override
  Widget build(BuildContext context) {
    final memoryBytes = _decodeBase64Image(imageValue);

    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFEAF5FF),
      backgroundImage: memoryBytes != null
          ? MemoryImage(memoryBytes)
          : (imageValue.trim().isNotEmpty ? NetworkImage(imageValue.trim()) : null)
              as ImageProvider<Object>?,
      child: imageValue.trim().isEmpty
          ? Text(
              name.isNotEmpty ? name[0].toUpperCase() : 'E',
              style: TextStyle(
                fontSize: radius * 0.6,
                fontWeight: FontWeight.w700,
              ),
            )
          : null,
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
