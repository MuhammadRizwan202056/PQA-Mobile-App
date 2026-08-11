
import 'package:flutter/material.dart';

import '../../models/user_profile.dart';
import '../auth/login_page.dart';
import '../auth/signup_page.dart';

class StartPage extends StatelessWidget {
  const StartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF5FAFF),
              Color(0xFFEAF3FF),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 144,
                      height: 144,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(color: const Color(0xFFD7E9FF)),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x12000000),
                            blurRadius: 18,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/logo.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'PQA MEDICAL SERVICES',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF123E7C),
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Employee Health & Wellness App',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF214E86),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _PortalCard(
                title: 'Employee Portal',
                subtitle:
                    'Select retired employee, login, generate letters, book appointments, and view reports.',
                icon: Icons.badge_outlined,
                iconBgColor: const Color(0xFFEAF5FF),
                iconColor: const Color(0xFF247CFF),
                accentColor: const Color(0xFF247CFF),
                onTap: () => _openRoleSheet(context, UserRole.employee),
              ),
              const SizedBox(height: 14),
              _PortalCard(
                title: 'Doctor Portal',
                subtitle:
                    'Approve letters, manage appointments, and medical reports.',
                icon: Icons.local_hospital_outlined,
                iconBgColor: const Color(0xFFEAFBF3),
                iconColor: const Color(0xFF1D9B5F),
                accentColor: const Color(0xFF1D9B5F),
                onTap: () => _openRoleSheet(context, UserRole.doctor),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFF5DE9B)),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Color(0xFF9A6700)),
                        SizedBox(width: 8),
                        Text(
                          'Important',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF7A5600),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Retired employees should use Employee Login and select their record from the retired employee list.',
                      style: TextStyle(height: 1.4),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Doctor accounts can continue using normal login and sign up.',
                      style: TextStyle(height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openRoleSheet(BuildContext context, UserRole role) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final isEmployee = role == UserRole.employee;

        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEmployee ? 'Employee Portal' : 'Doctor Portal',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isEmployee
                        ? 'Choose how you want to continue in the employee portal.'
                        : 'Choose how you want to continue in the doctor portal.',
                    style: const TextStyle(color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 16),
                  _SheetActionTile(
                    leadingIcon: Icons.login,
                    leadingBgColor: const Color(0xFFEAF5FF),
                    leadingIconColor: const Color(0xFF247CFF),
                    title:
                        isEmployee ? 'Login / Select Retired Employee' : 'Login',
                    subtitle: isEmployee
                        ? 'Open the retired employee selector and login from the list.'
                        : 'Login to doctor portal.',
                    onTap: () {
                      Navigator.pop(sheetContext);
                      Future.microtask(() {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LoginPage(role: role),
                          ),
                        );
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  _SheetActionTile(
                    leadingIcon:
                        isEmployee ? Icons.info_outline : Icons.person_add_alt_1,
                    leadingBgColor: isEmployee
                        ? const Color(0xFFFFF4DB)
                        : const Color(0xFFEAFBF3),
                    leadingIconColor: isEmployee
                        ? const Color(0xFFB7791F)
                        : const Color(0xFF1D9B5F),
                    title: isEmployee ? 'Employee Access Help' : 'Sign Up',
                    subtitle: isEmployee
                        ? 'See how retired employee access works.'
                        : 'Create a new doctor account.',
                    onTap: () {
                      Navigator.pop(sheetContext);
                      Future.microtask(() {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SignupPage(role: role),
                          ),
                        );
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PortalCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final Color accentColor;
  final VoidCallback onTap;

  const _PortalCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: accentColor.withOpacity(0.14)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x12000000),
                blurRadius: 18,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: iconBgColor,
                  child: Icon(icon, color: iconColor),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          height: 1.4,
                          color: Color(0xFF55657A),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 18,
                  color: accentColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetActionTile extends StatelessWidget {
  final IconData leadingIcon;
  final Color leadingBgColor;
  final Color leadingIconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SheetActionTile({
    required this.leadingIcon,
    required this.leadingBgColor,
    required this.leadingIconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FBFF),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE3ECF7)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: leadingBgColor,
                child: Icon(leadingIcon, color: leadingIconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}