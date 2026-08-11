
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../app.dart';
import '../../core/widgets/info_box.dart';
import '../start/start_page.dart';

class DoctorProfilePage extends StatefulWidget {
  const DoctorProfilePage({super.key});

  @override
  State<DoctorProfilePage> createState() => _DoctorProfilePageState();
}

class _DoctorProfilePageState extends State<DoctorProfilePage> {
  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final user = app.currentUser;

    if (user == null) {
      return const StartPage();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctor Profile'),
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
            child: _DoctorProfileHeaderCard(
              name: user.name,
              subtitle: user.email,
              imageValue: user.imageUrl,
            ),
          ),
          const SizedBox(height: 14),
          InfoBox(
            icon: Icons.medical_services,
            label: 'Specialist',
            value: user.specialist,
          ),
          const SizedBox(height: 10),
          InfoBox(
            icon: Icons.local_hospital,
            label: 'Hospital ID',
            value: user.hospitalId,
          ),
          const SizedBox(height: 10),
          InfoBox(
            icon: Icons.email_outlined,
            label: 'Email',
            value: user.email,
          ),
          const SizedBox(height: 10),
          InfoBox(
            icon: Icons.access_time,
            label: 'Working Hours',
            value: '${user.startHour}:00 - ${user.endHour}:00',
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _editProfile(context),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit Full Profile'),
          ),
        ],
      ),
    );
  }

  Future<void> _editProfile(BuildContext context) async {
    final app = AppScope.of(context);
    final user = app.currentUser;

    if (user == null) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const StartPage()),
        (route) => false,
      );
      return;
    }

    final nameController = TextEditingController(text: user.name);
    final emailController = TextEditingController(text: user.email);
    final specialistController = TextEditingController(text: user.specialist);
    final hospitalIdController = TextEditingController(text: user.hospitalId);
    final startHourController = TextEditingController(
      text: user.startHour.toString(),
    );
    final endHourController = TextEditingController(
      text: user.endHour.toString(),
    );
    final imageUrlController = TextEditingController(text: user.imageUrl);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          final previewImage = imageUrlController.text.trim().isNotEmpty
              ? imageUrlController.text.trim()
              : user.imageUrl;

          Future<void> pickFromGallery() async {
            final picker = ImagePicker();
            final XFile? pickedFile = await picker.pickImage(
              source: ImageSource.gallery,
              imageQuality: 85,
            );

            if (pickedFile == null) return;

            final bytes = await pickedFile.readAsBytes();
            if (bytes.isEmpty) return;

            final extension = pickedFile.name.contains('.')
                ? pickedFile.name.split('.').last.toLowerCase()
                : 'png';

            final mimeType = extension == 'jpg' || extension == 'jpeg'
                ? 'image/jpeg'
                : extension == 'gif'
                    ? 'image/gif'
                    : 'image/png';

            final base64Image = 'data:$mimeType;base64,${base64Encode(bytes)}';
            imageUrlController.text = base64Image;
            setDialogState(() {});
          }

          return AlertDialog(
            title: const Text('Edit Doctor Profile'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _DoctorEditableAvatar(
                    name: user.name,
                    imageValue: previewImage,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Aap image URL paste kar sakte hain ya mobile/browser se image select kar sakte hain.',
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
                    decoration: const InputDecoration(
                      labelText: 'Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: specialistController,
                    decoration: const InputDecoration(
                      labelText: 'Specialist',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: hospitalIdController,
                    decoration: const InputDecoration(
                      labelText: 'Hospital ID',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: startHourController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Start Hour',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: endHourController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'End Hour',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: imageUrlController,
                    onChanged: (_) => setDialogState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Image URL (Optional)',
                      border: const OutlineInputBorder(),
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
                  final startHour = int.tryParse(startHourController.text.trim());
                  final endHour = int.tryParse(endHourController.text.trim());

                  if (startHour == null || endHour == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Start Hour aur End Hour valid numbers honay chahiye',
                        ),
                      ),
                    );
                    return;
                  }

                  if (startHour < 0 ||
                      startHour > 23 ||
                      endHour < 0 ||
                      endHour > 23) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Hours 0 se 23 ke darmiyan honay chahiye'),
                      ),
                    );
                    return;
                  }

                  if (startHour >= endHour) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('End Hour, Start Hour se bara hona chahiye'),
                      ),
                    );
                    return;
                  }

                  final updatedImageUrl = imageUrlController.text.trim().isNotEmpty
                      ? imageUrlController.text.trim()
                      : user.imageUrl;

                  app.updateCurrentUser(
                    name: nameController.text.trim(),
                    email: emailController.text.trim(),
                    specialist: specialistController.text.trim(),
                    hospitalId: hospitalIdController.text.trim(),
                    startHour: startHour,
                    endHour: endHour,
                    imageUrl: updatedImageUrl,
                  );

                  Navigator.pop(dialogContext);
                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Profile updated successfully'),
                    ),
                  );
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
}

class _DoctorProfileHeaderCard extends StatelessWidget {
  final String name;
  final String subtitle;
  final String imageValue;

  const _DoctorProfileHeaderCard({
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
            _DoctorEditableAvatar(name: name, imageValue: imageValue, radius: 28),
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

class _DoctorEditableAvatar extends StatelessWidget {
  final String name;
  final String imageValue;
  final double radius;

  const _DoctorEditableAvatar({
    required this.name,
    required this.imageValue,
    this.radius = 36,
  });

  @override
  Widget build(BuildContext context) {
    final memoryBytes = _decodeBase64Image(imageValue);
    final trimmed = imageValue.trim();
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