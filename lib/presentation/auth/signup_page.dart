import 'package:flutter/material.dart';

import '../../app.dart';
import '../../models/user_profile.dart';
import '../../state/app_controller.dart';
import 'login_page.dart';

class SignupPage extends StatefulWidget {
  final UserRole role;

  const SignupPage({super.key, required this.role});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  String? selectedHospitalId;
  String? selectedSpecialist;
  bool isSubmitting = false;

  bool get _isEmployeeFlow => widget.role == UserRole.employee;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final specialists = selectedHospitalId == null
        ? <String>[]
        : app.specialistsForHospital(selectedHospitalId!);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${widget.role == UserRole.employee ? 'Employee' : 'Doctor'} Sign Up',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: _isEmployeeFlow
            ? _buildEmployeeInfoFlow(context)
            : _buildDoctorSignupFlow(context, app, specialists),
      ),
    );
  }

  List<Widget> _buildEmployeeInfoFlow(BuildContext context) {
    return [
      const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Retired Employee Access',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 10),
              Text(
                'Retired employees do not need manual sign up in this app.',
              ),
              SizedBox(height: 8),
              Text(
                'Your retired employee data already exists in the uploaded PQA employee record list.',
              ),
              SizedBox(height: 8),
              Text(
                'Use Employee Login, open the retired employee selector, choose your record, and continue.',
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      FilledButton.icon(
        onPressed: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const LoginPage(role: UserRole.employee),
            ),
          );
        },
        icon: const Icon(Icons.login),
        label: const Text('Open Employee Login'),
      ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.arrow_back),
        label: const Text('Back to Start'),
      ),
    ];
  }

  List<Widget> _buildDoctorSignupFlow(
    BuildContext context,
    AppController app,
    List<String> specialists,
  ) {
    return [
      TextField(
        controller: nameController,
        decoration: const InputDecoration(labelText: 'Name'),
      ),
      const SizedBox(height: 14),
      TextField(
        controller: emailController,
        keyboardType: TextInputType.emailAddress,
        decoration: const InputDecoration(labelText: 'Email'),
      ),
      const SizedBox(height: 14),
      TextField(
        controller: phoneController,
        keyboardType: TextInputType.phone,
        decoration: const InputDecoration(labelText: 'Phone'),
      ),
      const SizedBox(height: 14),
      TextField(
        controller: passwordController,
        obscureText: true,
        decoration: const InputDecoration(labelText: 'Password'),
      ),
      const SizedBox(height: 14),
      TextField(
        controller: confirmPasswordController,
        obscureText: true,
        decoration: const InputDecoration(labelText: 'Confirm Password'),
      ),
      const SizedBox(height: 14),
      DropdownButtonFormField<String>(
        value: selectedHospitalId,
        decoration: const InputDecoration(labelText: 'Hospital'),
        items: app.hospitals
            .map(
              (hospital) => DropdownMenuItem(
                value: hospital.id,
                child: Text(hospital.name),
              ),
            )
            .toList(),
        onChanged: (value) => setState(() {
          selectedHospitalId = value;
          selectedSpecialist = null;
        }),
      ),
      const SizedBox(height: 14),
      DropdownButtonFormField<String>(
        value: selectedSpecialist,
        decoration: const InputDecoration(labelText: 'Specialist'),
        items: specialists
            .map(
              (item) => DropdownMenuItem(value: item, child: Text(item)),
            )
            .toList(),
        onChanged: (value) => setState(() => selectedSpecialist = value),
      ),
      const SizedBox(height: 18),
      FilledButton(
        onPressed: isSubmitting ? null : () => _submit(context),
        child: isSubmitting
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: Colors.white,
                ),
              )
            : const Text('Create Account'),
      ),
    ];
  }

  Future<void> _submit(BuildContext context) async {
    final app = AppScope.of(context);
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final phone = phoneController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (name.isEmpty ||
        email.isEmpty ||
        phone.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      _showMessage(context, 'Please fill all required fields');
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      _showMessage(context, 'Please enter a valid email address');
      return;
    }

    if (phone.length < 7) {
      _showMessage(context, 'Please enter a valid phone number');
      return;
    }

    if (password.length < 6) {
      _showMessage(context, 'Password must be at least 6 characters');
      return;
    }

    if (password != confirmPassword) {
      _showMessage(context, 'Passwords do not match');
      return;
    }

    if (selectedHospitalId == null || selectedSpecialist == null) {
      _showMessage(context, 'Doctor hospital and specialist are required');
      return;
    }

    setState(() => isSubmitting = true);

    try {
      await Future<void>.delayed(const Duration(milliseconds: 300));

      final result = app.signUp(
        role: widget.role,
        name: name,
        email: email,
        password: password,
        phone: phone,
        hospitalId: selectedHospitalId ?? '',
        specialist: selectedSpecialist ?? '',
      );

      if (!mounted) return;
      setState(() => isSubmitting = false);

      if (!result.success) {
        _showMessage(context, result.message);
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );

      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Account Created'),
          content: const Text(
            'Doctor account created successfully. Dashboard is now available.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Continue'),
            ),
          ],
        ),
      );

      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (error) {
      if (!mounted) return;
      setState(() => isSubmitting = false);
      _showMessage(context, 'Signup failed: $error');
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}
