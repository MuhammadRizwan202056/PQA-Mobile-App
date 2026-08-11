
// import 'dart:async';

// import 'package:flutter/material.dart';

// import 'core/theme/app_theme.dart';
// import 'models/user_profile.dart';
// import 'presentation/doctor/doctor_home_page.dart';
// import 'presentation/employee/employee_home_page.dart';
// import 'presentation/start/start_page.dart';
// import 'state/app_controller.dart';

// class PqaMedicalApp extends StatefulWidget {
//   const PqaMedicalApp({super.key});

//   @override
//   State<PqaMedicalApp> createState() => _PqaMedicalAppState();
// }

// class _PqaMedicalAppState extends State<PqaMedicalApp> {
//   late final AppController controller;
//   late final Future<void> _bootFuture;

//   @override
//   void initState() {
//     super.initState();
//     controller = AppController();
//     _bootFuture = _initializeApp();
//   }

//   Future<void> _initializeApp() async {
//     await Future.wait([
//       controller.seed(),
//       Future.delayed(const Duration(seconds: 3)),
//     ]);
//   }

//   @override
//   void dispose() {
//     controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return AppScope(
//       controller: controller,
//       child: MaterialApp(
//         debugShowCheckedModeBanner: false,
//         title: 'PQA Medical App',
//         theme: AppTheme.light(),
//         home: FutureBuilder<void>(
//           future: _bootFuture,
//           builder: (context, snapshot) {
//             if (snapshot.connectionState != ConnectionState.done) {
//               return const _AppSplashPage();
//             }
//             if (snapshot.hasError) {
//               return _AppErrorPage(error: snapshot.error.toString());
//             }
//             return AnimatedBuilder(
//               animation: controller,
//               builder: (context, _) {
//                 final user = controller.currentUser;
//                 if (user == null) {
//                   return const StartPage();
//                 }

//                 final portal = user.role == UserRole.employee
//                     ? const EmployeeHomePage()
//                     : DoctorHomePage(user: user);

//                 return _PortalSessionWrapper(
//                   key: ValueKey('${user.role.name}-${user.id}'),
//                   sessionKey: '${user.role.name}-${user.id}',
//                   controller: controller,
//                   child: portal,
//                 );
//               },
//             );
//           },
//         ),
//       ),
//     );
//   }
// }

// class AppScope extends InheritedNotifier<AppController> {
//   const AppScope({
//     super.key,
//     required AppController controller,
//     required Widget child,
//   }) : super(notifier: controller, child: child);

//   static AppController of(BuildContext context) {
//     final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
//     assert(scope != null, 'AppScope not found');
//     return scope!.notifier!;
//   }
// }


// class _PortalSessionWrapper extends StatefulWidget {
//   final String sessionKey;
//   final AppController controller;
//   final Widget child;

//   const _PortalSessionWrapper({
//     super.key,
//     required this.sessionKey,
//     required this.controller,
//     required this.child,
//   });

//   @override
//   State<_PortalSessionWrapper> createState() => _PortalSessionWrapperState();
// }

// class _PortalSessionWrapperState extends State<_PortalSessionWrapper> {
//   static const Duration _popupDelay = Duration(minutes: 3);
//   static const Duration _countdownDuration = Duration(seconds: 15);

//   Timer? _popupTimer;
//   Timer? _countdownTimer;
//   final ValueNotifier<int> _countdownNotifier = ValueNotifier<int>(
//     _countdownDuration.inSeconds,
//   );
//   bool _dialogVisible = false;
//   BuildContext? _dialogContext;

//   @override
//   void initState() {
//     super.initState();
//     _startPopupTimer();
//   }

//   @override
//   void didUpdateWidget(covariant _PortalSessionWrapper oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (oldWidget.sessionKey != widget.sessionKey) {
//       _resetSessionTimer();
//     }
//   }

//   @override
//   void dispose() {
//     _popupTimer?.cancel();
//     _countdownTimer?.cancel();
//     _countdownNotifier.dispose();
//     super.dispose();
//   }

//   void _handleUserActivity([PointerEvent? _]) {
//     if (!mounted || _dialogVisible || widget.controller.currentUser == null) {
//       return;
//     }
//     _startPopupTimer();
//   }

//   void _resetSessionTimer() {
//     _dismissDialog();
//     _startPopupTimer();
//   }

//   void _startPopupTimer() {
//     _popupTimer?.cancel();
//     _countdownTimer?.cancel();
//     _dialogVisible = false;
//     _countdownNotifier.value = _countdownDuration.inSeconds;
//     if (widget.controller.currentUser == null) {
//       return;
//     }
//     _popupTimer = Timer(_popupDelay, _showSessionPopup);
//   }

//   void _showSessionPopup() {
//     if (!mounted || _dialogVisible || widget.controller.currentUser == null) {
//       return;
//     }
//     _dialogVisible = true;
//     _countdownNotifier.value = _countdownDuration.inSeconds;
//     _countdownTimer?.cancel();
//     _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       final next = _countdownNotifier.value - 1;
//       if (next <= 0) {
//         timer.cancel();
//         _autoLogout();
//         return;
//       }
//       _countdownNotifier.value = next;
//     });

//     showGeneralDialog<void>(
//       context: context,
//       barrierDismissible: false,
//       barrierLabel: 'Portal Session Timeout',
//       barrierColor: Colors.black.withOpacity(0.25),
//       transitionDuration: const Duration(milliseconds: 180),
//       pageBuilder: (dialogContext, animation, secondaryAnimation) {
//         _dialogContext = dialogContext;
//         return SafeArea(
//           child: Align(
//             alignment: Alignment.topCenter,
//             child: Padding(
//               padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
//               child: Material(
//                 color: Colors.transparent,
//                 child: Container(
//                   constraints: const BoxConstraints(maxWidth: 520),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(18),
//                     boxShadow: const [
//                       BoxShadow(
//                         color: Color(0x26000000),
//                         blurRadius: 18,
//                         offset: Offset(0, 10),
//                       ),
//                     ],
//                   ),
//                   child: Padding(
//                     padding: const EdgeInsets.all(16),
//                     child: ValueListenableBuilder<int>(
//                       valueListenable: _countdownNotifier,
//                       builder: (context, secondsLeft, _) {
//                         return Column(
//                           mainAxisSize: MainAxisSize.min,
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Row(
//                               children: const [
//                                 Icon(Icons.access_time_rounded, color: Color(0xFF123E7C)),
//                                 SizedBox(width: 10),
//                                 Expanded(
//                                   child: Text(
//                                     'Portal Session',
//                                     style: TextStyle(
//                                       fontSize: 18,
//                                       fontWeight: FontWeight.w700,
//                                       color: Color(0xFF123E7C),
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 12),
//                             const Text(
//                               'Do you want to continue using this portal?',
//                               style: TextStyle(
//                                 fontSize: 15,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                             const SizedBox(height: 8),
//                             Text(
//                               'If you do not respond, you will be signed out automatically in $secondsLeft seconds.',
//                               style: const TextStyle(fontSize: 14, color: Color(0xFF4B5563)),
//                             ),
//                             const SizedBox(height: 14),
//                             Align(
//                               alignment: Alignment.centerRight,
//                               child: FilledButton(
//                                 onPressed: _continueSession,
//                                 child: const Text('Continue Session'),
//                               ),
//                             ),
//                           ],
//                         );
//                       },
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//       transitionBuilder: (context, animation, secondaryAnimation, child) {
//         final curved = CurvedAnimation(parent: animation, curve: Curves.easeOut);
//         return FadeTransition(
//           opacity: curved,
//           child: SlideTransition(
//             position: Tween<Offset>(
//               begin: const Offset(0, -0.08),
//               end: Offset.zero,
//             ).animate(curved),
//             child: child,
//           ),
//         );
//       },
//     ).whenComplete(() {
//       _dialogContext = null;
//     });
//   }

//   void _continueSession() {
//     _countdownTimer?.cancel();
//     _dismissDialog();
//     _dialogVisible = false;
//     _countdownNotifier.value = _countdownDuration.inSeconds;
//     _startPopupTimer();
//   }

//   void _dismissDialog() {
//     if (_dialogContext != null && Navigator.of(_dialogContext!, rootNavigator: true).canPop()) {
//       Navigator.of(_dialogContext!, rootNavigator: true).pop();
//     }
//     _dialogContext = null;
//   }

//   void _autoLogout() {
//     _popupTimer?.cancel();
//     _countdownTimer?.cancel();
//     _dismissDialog();
//     _dialogVisible = false;
//     _countdownNotifier.value = _countdownDuration.inSeconds;
//     widget.controller.logout();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Listener(
//       behavior: HitTestBehavior.translucent,
//       onPointerDown: _handleUserActivity,
//       onPointerMove: _handleUserActivity,
//       child: widget.child,
//     );
//   }
// }

// class _AppSplashPage extends StatelessWidget {

//   const _AppSplashPage();

//   @override
//   Widget build(BuildContext context) {
//     return const Scaffold(
//       body: ColoredBox(
//         color: Colors.white,
//         child: Center(
//           child: _SplashImage(),
//         ),
//       ),
//     );
//   }
// }

// class _SplashImage extends StatelessWidget {
//   const _SplashImage();

//   static const String _fallbackSplashUrl =
//       'https://t90182928570.p.clickup-attachments.com/t90182928570/6cda096c-b380-4d7f-a2cc-aaa7d1b38586/image.png';

//   @override
//   Widget build(BuildContext context) {
//     return SizedBox.expand(
//       child: Image.asset(
//         'assets/images/splash_screen.png',
//         fit: BoxFit.contain,
//         alignment: Alignment.center,
//         errorBuilder: (context, error, stackTrace) {
//           return Image.network(
//             _fallbackSplashUrl,
//             fit: BoxFit.contain,
//             alignment: Alignment.center,
//             errorBuilder: (context, error, stackTrace) {
//               return const Center(
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(
//                       Icons.local_hospital_outlined,
//                       size: 56,
//                       color: Color(0xFF123E7C),
//                     ),
//                     SizedBox(height: 16),
//                     Text(
//                       'PQA MEDICAL SERVICES',
//                       style: TextStyle(
//                         fontSize: 28,
//                         fontWeight: FontWeight.w800,
//                         color: Color(0xFF123E7C),
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
//                     SizedBox(height: 8),
//                     Text(
//                       'Employee Health & Wellness App',
//                       style: TextStyle(
//                         fontSize: 18,
//                         color: Color(0xFF123E7C),
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
//                   ],
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }

// class _AppErrorPage extends StatelessWidget {
//   final String error;

//   const _AppErrorPage({required this.error});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('App Error')),
//       body: Padding(
//         padding: const EdgeInsets.all(24),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'The app could not finish loading.',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 12),
//             Text(error),
//           ],
//         ),
//       ),
//     );
//   }
// }

















import 'dart:async';

import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'models/user_profile.dart';
import 'presentation/doctor/doctor_home_page.dart';
import 'presentation/employee/employee_home_page.dart';
import 'presentation/start/start_page.dart';
import 'state/app_controller.dart';

class PqaMedicalApp extends StatefulWidget {
  const PqaMedicalApp({super.key});

  @override
  State<PqaMedicalApp> createState() => _PqaMedicalAppState();
}

class _PqaMedicalAppState extends State<PqaMedicalApp> {
  late final AppController controller;
  late final Future<void> _bootFuture;

  @override
  void initState() {
    super.initState();
    controller = AppController();
    _bootFuture = _initializeApp();
  }

  Future<void> _initializeApp() async {
    await Future.wait([
      controller.seed(),
      Future.delayed(const Duration(seconds: 3)),
    ]);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: controller,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'PQA Medical App',
        theme: AppTheme.light(),
        home: FutureBuilder<void>(
          future: _bootFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const _AppSplashPage();
            }
            if (snapshot.hasError) {
              return _AppErrorPage(error: snapshot.error.toString());
            }
            return AnimatedBuilder(
              animation: controller,
              builder: (context, _) {
                final user = controller.currentUser;
                if (user == null) {
                  return const StartPage();
                }

                final portal = user.role == UserRole.employee
                    ? const EmployeeHomePage()
                    : DoctorHomePage(user: user);

                return _PortalSessionWrapper(
                  key: ValueKey('${user.role.name}-${user.id}'),
                  sessionKey: '${user.role.name}-${user.id}',
                  controller: controller,
                  child: portal,
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required Widget child,
  }) : super(notifier: controller, child: child);

  static AppController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found');
    return scope!.notifier!;
  }
}


class _PortalSessionWrapper extends StatefulWidget {
  final String sessionKey;
  final AppController controller;
  final Widget child;

  const _PortalSessionWrapper({
    super.key,
    required this.sessionKey,
    required this.controller,
    required this.child,
  });

  @override
  State<_PortalSessionWrapper> createState() => _PortalSessionWrapperState();
}

class _PortalSessionWrapperState extends State<_PortalSessionWrapper>
    with WidgetsBindingObserver {
  static const Duration _popupDelay = Duration(minutes: 3);
  static const Duration _countdownDuration = Duration(seconds: 15);

  Timer? _popupTimer;
  Timer? _countdownTimer;
  final ValueNotifier<int> _countdownNotifier = ValueNotifier<int>(
    _countdownDuration.inSeconds,
  );
  bool _showPopup = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startPopupTimer();
  }

  @override
  void didUpdateWidget(covariant _PortalSessionWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sessionKey != widget.sessionKey) {
      _resetSessionTimer();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (widget.controller.currentUser == null) {
      return;
    }

    if (state == AppLifecycleState.resumed) {
      _resetSessionTimer();
      return;
    }

    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _forceLogoutOnAppClose();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _popupTimer?.cancel();
    _countdownTimer?.cancel();
    _countdownNotifier.dispose();
    super.dispose();
  }

  void _handleUserActivity([PointerEvent? _]) {
    if (!mounted || _showPopup || widget.controller.currentUser == null) {
      return;
    }
    _startPopupTimer();
  }

  void _resetSessionTimer() {
    if (!mounted) return;
    setState(() {
      _showPopup = false;
    });
    _startPopupTimer();
  }

  void _startPopupTimer() {
    _popupTimer?.cancel();
    _countdownTimer?.cancel();
    _countdownNotifier.value = _countdownDuration.inSeconds;
    if (mounted) {
      setState(() {
        _showPopup = false;
      });
    }
    if (widget.controller.currentUser == null) {
      return;
    }
    _popupTimer = Timer(_popupDelay, _showSessionPopup);
  }

  void _showSessionPopup() {
    if (!mounted || _showPopup || widget.controller.currentUser == null) {
      return;
    }

    setState(() {
      _showPopup = true;
    });

    _countdownNotifier.value = _countdownDuration.inSeconds;
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final next = _countdownNotifier.value - 1;
      if (next <= 0) {
        timer.cancel();
        _autoLogout();
        return;
      }
      _countdownNotifier.value = next;
    });
  }

  void _continueSession() {
    _countdownTimer?.cancel();
    if (mounted) {
      setState(() {
        _showPopup = false;
      });
    }
    _countdownNotifier.value = _countdownDuration.inSeconds;
    _startPopupTimer();
  }

  void _autoLogout() {
    _popupTimer?.cancel();
    _countdownTimer?.cancel();
    if (mounted) {
      setState(() {
        _showPopup = false;
      });
    }
    _countdownNotifier.value = _countdownDuration.inSeconds;
    widget.controller.logout();
  }

  void _forceLogoutOnAppClose() {
    _popupTimer?.cancel();
    _countdownTimer?.cancel();
    if (mounted && _showPopup) {
      setState(() {
        _showPopup = false;
      });
    }
    _countdownNotifier.value = _countdownDuration.inSeconds;
    widget.controller.logout();
  }

  Widget _buildPortalPopup() {
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Material(
            color: Colors.transparent,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 560),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFF123E7C).withOpacity(0.10)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x26000000),
                    blurRadius: 18,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ValueListenableBuilder<int>(
                  valueListenable: _countdownNotifier,
                  builder: (context, secondsLeft, _) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: const [
                            Icon(
                              Icons.access_time_rounded,
                              color: Color(0xFF123E7C),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Portal Session',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF123E7C),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Do you want to continue this session?',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'If you do not respond, this portal will sign out automatically in $secondsLeft seconds.',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF4B5563),
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton(
                            onPressed: _continueSession,
                            child: const Text('Continue Session'),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _handleUserActivity,
      onPointerMove: _handleUserActivity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (_showPopup)
            Positioned.fill(
              child: ColoredBox(
                color: Color(0x16000000),
                child: _buildPortalPopup(),
              ),
            ),
        ],
      ),
    );
  }
}

class _AppSplashPage extends StatelessWidget {

  const _AppSplashPage();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: ColoredBox(
        color: Colors.white,
        child: Center(
          child: _SplashImage(),
        ),
      ),
    );
  }
}

class _SplashImage extends StatelessWidget {
  const _SplashImage();

  static const String _fallbackSplashUrl =
      'https://t90182928570.p.clickup-attachments.com/t90182928570/6cda096c-b380-4d7f-a2cc-aaa7d1b38586/image.png';

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Image.asset(
        'assets/images/splash_screen.png',
        fit: BoxFit.contain,
        alignment: Alignment.center,
        errorBuilder: (context, error, stackTrace) {
          return Image.network(
            _fallbackSplashUrl,
            fit: BoxFit.contain,
            alignment: Alignment.center,
            errorBuilder: (context, error, stackTrace) {
              return const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.local_hospital_outlined,
                      size: 56,
                      color: Color(0xFF123E7C),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'PQA MEDICAL SERVICES',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF123E7C),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Employee Health & Wellness App',
                      style: TextStyle(
                        fontSize: 18,
                        color: Color(0xFF123E7C),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _AppErrorPage extends StatelessWidget {
  final String error;

  const _AppErrorPage({required this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('App Error')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'The app could not finish loading.',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(error),
          ],
        ),
      ),
    );
  }
}