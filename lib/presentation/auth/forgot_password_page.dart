
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';

// import '../../models/user_profile.dart';

// class ForgotPasswordPage extends StatefulWidget {
//   final UserRole role;
//   const ForgotPasswordPage({super.key, required this.role});

//   @override
//   State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
// }

// class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
//   final emailController = TextEditingController();
//   bool _isSending = false;

//   @override
//   void dispose() {
//     emailController.dispose();
//     super.dispose();
//   }

//   Future<void> _sendResetLink() async {
//     final email = emailController.text.trim();

//     if (email.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please enter your registered email.')),
//       );
//       return;
//     }

//     setState(() {
//       _isSending = true;
//     });

//     try {
//       await FirebaseAuth.instance.sendPasswordResetEmail(email: email);

//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Password reset link sent to $email')),
//       );
//     } on FirebaseAuthException catch (error) {
//       if (!mounted) return;

//       String message;
//       switch (error.code) {
//         case 'invalid-email':
//           message = 'Please enter a valid email address.';
//           break;
//         case 'user-not-found':
//           message = 'No account found for this email.';
//           break;
//         case 'too-many-requests':
//           message = 'Too many attempts. Please try again later.';
//           break;
//         case 'network-request-failed':
//           message = 'Network error. Please check your internet connection.';
//           break;
//         default:
//           message = error.message?.trim().isNotEmpty == true
//               ? error.message!.trim()
//               : 'Unable to send reset link right now.';
//       }

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(message)),
//       );
//     } catch (_) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Unable to send reset link right now.'),
//         ),
//       );
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isSending = false;
//         });
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Forgot Password')),
//       body: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           children: [
//             TextField(
//               controller: emailController,
//               keyboardType: TextInputType.emailAddress,
//               autofillHints: const [AutofillHints.email],
//               textInputAction: TextInputAction.done,
//               onSubmitted: (_) {
//                 if (!_isSending) {
//                   _sendResetLink();
//                 }
//               },
//               decoration: const InputDecoration(labelText: 'Registered Email'),
//             ),
//             const SizedBox(height: 18),
//             FilledButton(
//               onPressed: _isSending ? null : _sendResetLink,
//               child: _isSending
//                   ? const SizedBox(
//                       width: 18,
//                       height: 18,
//                       child: CircularProgressIndicator(strokeWidth: 2),
//                     )
//                   : const Text('Send Reset Link'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }



















import 'package:flutter/material.dart';

import '../../app.dart';
import '../../models/user_profile.dart';

class ForgotPasswordPage extends StatefulWidget {
  final UserRole role;
  final String registeredEmail;

  const ForgotPasswordPage({
    super.key,
    required this.role,
    required this.registeredEmail,
  });

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool _isSaving = false;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _updatePassword() async {
    final email = widget.registeredEmail.trim();
    final newPassword = newPasswordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please go back and enter doctor email on login page first.'),
        ),
      );
      return;
    }

    if (newPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter new password.')),
      );
      return;
    }

    if (confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please confirm your new password.')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final app = AppScope.of(context);
    final result = app.resetDoctorPassword(
      email: email,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
    );

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message)),
    );

    if (result.success) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Forgot Password')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Set a new password for the doctor account you entered on the login screen.',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF64748B),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: newPasswordController,
              obscureText: _obscureNewPassword,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Enter New Password',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _obscureNewPassword = !_obscureNewPassword;
                    });
                  },
                  icon: Icon(
                    _obscureNewPassword
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: confirmPasswordController,
              obscureText: _obscureConfirmPassword,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) {
                if (!_isSaving) {
                  _updatePassword();
                }
              },
              decoration: InputDecoration(
                labelText: 'Confirm Password',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _obscureConfirmPassword = !_obscureConfirmPassword;
                    });
                  },
                  icon: Icon(
                    _obscureConfirmPassword
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isSaving ? null : _updatePassword,
                child: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Update Password'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}