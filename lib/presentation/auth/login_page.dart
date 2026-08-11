
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app.dart';
import '../../models/user_profile.dart';
import '../../presentation/doctor/doctor_home_page.dart';
import '../../presentation/employee/employee_home_page.dart';
import '../../state/app_controller.dart';
import 'forgot_password_page.dart';

class LoginPage extends StatefulWidget {
  final UserRole role;

  const LoginPage({super.key, required this.role});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  UserProfile? selectedEmployee;
  bool obscure = true;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  bool get _isEmployeeLogin => widget.role == UserRole.employee;

  String _employeePasswordStorageKey(UserProfile employee) {
    return 'employee_custom_password_${employee.id}';
  }

  Future<String> _getEmployeePassword(UserProfile employee) async {
    final prefs = await SharedPreferences.getInstance();
    final savedPassword = prefs.getString(_employeePasswordStorageKey(employee));

    if (savedPassword != null && savedPassword.trim().isNotEmpty) {
      return savedPassword.trim();
    }

    return employee.employeeNo.trim();
  }

  Future<void> _saveEmployeePassword(
    UserProfile employee,
    String newPassword,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _employeePasswordStorageKey(employee),
      newPassword.trim(),
    );
  }

  List<UserProfile> _retiredEmployees(AppController app) {
    final employees = app.employees
        .where((user) => user.retiredEmployee && user.employeeNo.isNotEmpty)
        .toList();
    employees.sort((a, b) => a.name.compareTo(b.name));
    return employees;
  }

  Future<void> _openEmployeePicker(
    BuildContext context,
    List<UserProfile> employees,
  ) async {
    final picked = await showModalBottomSheet<UserProfile>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        final searchController = TextEditingController();

        return StatefulBuilder(
          builder: (context, setModalState) {
            final query = searchController.text.trim().toLowerCase();
            final filtered = employees.where((employee) {
              if (query.isEmpty) return true;
              return employee.employeeNo.toLowerCase().contains(query) ||
                  employee.name.toLowerCase().contains(query) ||
                  employee.designation.toLowerCase().contains(query) ||
                  employee.departmentName.toLowerCase().contains(query);
            }).toList();

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 8,
                  bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16,
                ),
                child: SizedBox(
                  height: MediaQuery.of(sheetContext).size.height * 0.8,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Select Retired Employee',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: searchController,
                        onChanged: (_) => setModalState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Search employee no, name, designation',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.search),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: filtered.isEmpty
                            ? const Center(
                                child: Text('No retired employee found.'),
                              )
                            : ListView.separated(
                                itemCount: filtered.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 8),
                                itemBuilder: (context, index) {
                                  final employee = filtered[index];
                                  return Card(
                                    child: ListTile(
                                      onTap: () => Navigator.pop(
                                        sheetContext,
                                        employee,
                                      ),
                                      title: Text(employee.name),
                                      subtitle: Text(
                                        '${employee.employeeNo}  ${employee.designation}  ${employee.departmentName}',
                                      ),
                                      trailing: const Icon(
                                        Icons.chevron_right,
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        selectedEmployee = picked;
      });
    }
  }

  Future<bool> _verifyEmployeePassword(BuildContext context) async {
    if (selectedEmployee == null) return false;

    final passwordDialogController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    bool obscurePassword = true;
    bool obscureNewPassword = true;
    bool obscureConfirmPassword = true;
    bool isResetMode = false;

    String? passwordError;
    String? newPasswordError;
    String? confirmPasswordError;

    try {
      final result = await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (dialogContext) {
              return StatefulBuilder(
                builder: (context, setDialogState) {
                  Future<void> verifyPassword() async {
                    final enteredPassword = passwordDialogController.text.trim();
                    final expectedPassword =
                        await _getEmployeePassword(selectedEmployee!);

                    if (enteredPassword == expectedPassword) {
                      if (!dialogContext.mounted) return;
                      Navigator.of(dialogContext).pop(true);
                    } else {
                      setDialogState(() {
                        passwordError = 'Invalid password';
                      });
                    }
                  }

                  Future<void> saveNewPassword() async {
                    final newPassword = newPasswordController.text.trim();
                    final confirmPassword =
                        confirmPasswordController.text.trim();

                    setDialogState(() {
                      newPasswordError = null;
                      confirmPasswordError = null;
                    });

                    if (newPassword.isEmpty) {
                      setDialogState(() {
                        newPasswordError = 'Enter new password';
                      });
                      return;
                    }

                    if (confirmPassword.isEmpty) {
                      setDialogState(() {
                        confirmPasswordError = 'Confirm your password';
                      });
                      return;
                    }

                    if (newPassword != confirmPassword) {
                      setDialogState(() {
                        confirmPasswordError = 'Passwords do not match';
                      });
                      return;
                    }

                    await _saveEmployeePassword(selectedEmployee!, newPassword);

                    passwordDialogController.text = newPassword;

                    if (!dialogContext.mounted) return;
                    Navigator.of(dialogContext).pop(true);
                  }

                  return AlertDialog(
                    title: Text(
                      isResetMode
                          ? 'Reset Employee Password'
                          : 'Employee Password Required',
                    ),
                    content: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isResetMode
                                ? 'Set a new password for ${selectedEmployee!.name}'
                                : 'Enter password for ${selectedEmployee!.name}',
                          ),
                          const SizedBox(height: 12),
                          if (!isResetMode) ...[
                            TextField(
                              controller: passwordDialogController,
                              obscureText: obscurePassword,
                              autofocus: true,
                              onSubmitted: (_) async => verifyPassword(),
                              decoration: InputDecoration(
                                labelText: 'Password',
                                errorText: passwordError,
                                border: const OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    setDialogState(() {
                                      obscurePassword = !obscurePassword;
                                    });
                                  },
                                  icon: Icon(
                                    obscurePassword
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {
                                  setDialogState(() {
                                    isResetMode = true;
                                    passwordError = null;
                                    newPasswordError = null;
                                    confirmPasswordError = null;
                                    newPasswordController.clear();
                                    confirmPasswordController.clear();
                                  });
                                },
                                child: const Text('Forgot Password?'),
                              ),
                            ),
                          ] else ...[
                            TextField(
                              controller: newPasswordController,
                              obscureText: obscureNewPassword,
                              autofocus: true,
                              decoration: InputDecoration(
                                labelText: 'New Password',
                                errorText: newPasswordError,
                                border: const OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    setDialogState(() {
                                      obscureNewPassword = !obscureNewPassword;
                                    });
                                  },
                                  icon: Icon(
                                    obscureNewPassword
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: confirmPasswordController,
                              obscureText: obscureConfirmPassword,
                              onSubmitted: (_) async => saveNewPassword(),
                              decoration: InputDecoration(
                                labelText: 'Confirm Password',
                                errorText: confirmPasswordError,
                                border: const OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    setDialogState(() {
                                      obscureConfirmPassword =
                                          !obscureConfirmPassword;
                                    });
                                  },
                                  icon: Icon(
                                    obscureConfirmPassword
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {
                                  setDialogState(() {
                                    isResetMode = false;
                                    passwordError = null;
                                    newPasswordError = null;
                                    confirmPasswordError = null;
                                  });
                                },
                                child: const Text('Back to Login'),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () async {
                          if (isResetMode) {
                            await saveNewPassword();
                          } else {
                            await verifyPassword();
                          }
                        },
                        child: Text(isResetMode ? 'Save Password' : 'Verify'),
                      ),
                    ],
                  );
                },
              );
            },
          ) ??
          false;

      return result;
    } finally {
      passwordDialogController.dispose();
      newPasswordController.dispose();
      confirmPasswordController.dispose();
    }
  }

  void _goToDashboard(BuildContext context) {
    final app = AppScope.of(context);
    final currentUser = app.currentUser;

    if (currentUser == null) return;

    final Widget targetPage = currentUser.role == UserRole.employee
        ? const EmployeeHomePage()
        : DoctorHomePage(user: currentUser);

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => targetPage),
      (route) => false,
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

  Future<void> _loginAsSelectedEmployee(
    BuildContext context,
    AppController app,
  ) async {
    if (selectedEmployee == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a retired employee first'),
        ),
      );
      return;
    }

    final isVerified = await _verifyEmployeePassword(context);
    if (!isVerified) return;

    final employee = app.employeeById(selectedEmployee!.id) ?? selectedEmployee!;
    app.setCurrentUser(employee);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Login successful')),
    );

    _goToDashboard(context);
  }

  void _loginWithEmailPassword(BuildContext context, AppController app) {
    final result = app.login(
      role: widget.role,
      email: emailController.text.trim(),
      password: passwordController.text,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message)),
    );

    if (result.success) {
      _goToDashboard(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final retiredEmployees = _retiredEmployees(app);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${widget.role == UserRole.employee ? 'Employee' : 'Doctor'} Login',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: _isEmployeeLogin
            ? [
                OutlinedButton.icon(
                  onPressed: retiredEmployees.isEmpty
                      ? null
                      : () => _openEmployeePicker(context, retiredEmployees),
                  icon: const Icon(Icons.badge_outlined),
                  label: Text(
                    selectedEmployee == null
                        ? 'Select Retired Employee'
                        : '${selectedEmployee!.employeeNo} - ${selectedEmployee!.name}',
                  ),
                ),
                const SizedBox(height: 14),
                if (selectedEmployee != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            selectedEmployee!.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _detailRow('Employee No', selectedEmployee!.employeeNo),
                          _detailRow('Designation', selectedEmployee!.designation),
                          _detailRow('Department', selectedEmployee!.departmentName),
                          _detailRow(
                            'Department Code',
                            selectedEmployee!.departmentCode,
                          ),
                          _detailRow(
                            'Date of Birth',
                            selectedEmployee!.dateOfBirth,
                          ),
                          _detailRow(
                            'Job Start Date',
                            selectedEmployee!.jobStartDate,
                          ),
                          _detailRow('Job End Date', selectedEmployee!.jobEndDate),
                          _detailRow(
                            'Job End Reason',
                            selectedEmployee!.jobEndReason,
                          ),
                          _detailRow('Active Flag', selectedEmployee!.activeFlag),
                        ],
                      ),
                    ),
                  )
                else
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Click "Select Retired Employee" to search for an employee and load their profile information.',
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => _loginAsSelectedEmployee(context, app),
                  child: const Text('Login as Selected Employee'),
                ),
              ]
            : [
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: passwordController,
                  obscureText: obscure,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => obscure = !obscure),
                      icon: Icon(
                        obscure ? Icons.visibility_off : Icons.visibility,
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      final email = emailController.text.trim();
                      if (email.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Enter doctor email first, then reset password.'),
                          ),
                        );
                        return;
                      }
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ForgotPasswordPage(
                            role: widget.role,
                            registeredEmail: email,
                          ),
                        ),
                      );
                    },
                    child: const Text('Forgot Password?'),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => _loginWithEmailPassword(context, app),
                  child: const Text('Login'),
                ),
              ],
      ),
    );
  }
}