// Raíz de la app: decide qué pantalla mostrar según el momento
// (bienvenida › presentación › cuenta › app principal).

import 'package:flutter/material.dart';

import 'screens/auth_screens.dart';
import 'screens/shell.dart';
import 'screens/welcome_screens.dart';
import 'services/cloud_service.dart';
import 'state/app_store.dart';
import 'theme.dart';

enum _Stage { welcome, onboarding, auth, created, verify, app }

class AutoOMotoApp extends StatefulWidget {
  const AutoOMotoApp({super.key});

  @override
  State<AutoOMotoApp> createState() => _AutoOMotoAppState();
}

class _AutoOMotoAppState extends State<AutoOMotoApp> {
  final store = AppStore();
  _Stage stage = _Stage.welcome;

  @override
  void initState() {
    super.initState();
    // Si ya había una sesión iniciada en Firebase, se entra directo.
    final user = CloudService.currentUser;
    if (user != null) {
      store.connect(user.uid, user.email);
      stage = _Stage.app;
    }
  }

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  void go(_Stage next) => setState(() => stage = next);

  void onAuthenticated(bool isNew) {
    final user = CloudService.currentUser;
    if (user != null) store.connect(user.uid, user.email);
    go(isNew ? _Stage.created : _Stage.app);
  }

  Future<void> logout() async {
    if (store.isCloud) await CloudService.signOut();
    store.disconnect();
    go(_Stage.auth);
  }

  Widget _screen() {
    switch (stage) {
      case _Stage.welcome:
        return WelcomeScreen(
          onStart: () => go(_Stage.onboarding),
          onLogin: () => go(_Stage.auth),
        );
      case _Stage.onboarding:
        return OnboardingScreen(onDone: () => go(_Stage.auth));
      case _Stage.auth:
        return AuthScreen(
          onAuthenticated: onAuthenticated,
          onDemo: () {
            store.startDemo('Invitado');
            go(_Stage.app);
          },
        );
      case _Stage.created:
        return AccountCreatedScreen(name: store.userName, onContinue: () => go(_Stage.verify));
      case _Stage.verify:
        return VerifyEmailScreen(email: store.email ?? '', onContinue: () => go(_Stage.app));
      case _Stage.app:
        return AppShell(store: store, onLogout: logout);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '¿Auto o moto?',
      theme: buildTheme(),
      builder: (context, child) => ResponsiveFrame(child: child ?? const SizedBox.shrink()),
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: KeyedSubtree(key: ValueKey(stage), child: _screen()),
      ),
    );
  }
}

/// En pantallas anchas (computadora) muestra la app dentro de un "celular".
class ResponsiveFrame extends StatelessWidget {
  const ResponsiveFrame({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth > 600;
        if (!wide) return child;
        return Container(
          color: const Color(0xFFE3EAF4),
          alignment: Alignment.center,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 430, maxHeight: 920),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              boxShadow: const [BoxShadow(color: Color(0x2218365E), blurRadius: 40, offset: Offset(0, 18))],
            ),
            clipBehavior: Clip.antiAlias,
            child: child,
          ),
        );
      },
    );
  }
}
