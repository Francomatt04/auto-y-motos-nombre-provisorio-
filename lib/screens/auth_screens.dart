// Pantallas de cuenta: login (02), registro (03), recuperar contraseña (04),
// cuenta creada (05) y verificación de correo (06).

import 'package:flutter/material.dart';

import '../services/cloud_service.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// 02 · Login y 03 · Registro (la misma pantalla cambia de modo).
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.onAuthenticated, required this.onDemo});

  /// Se llama al entrar con Firebase. isNew = true si recién se registró.
  final void Function(bool isNew) onAuthenticated;

  /// Se llama al elegir "Explorar demo sin cuenta".
  final VoidCallback onDemo;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();
  bool createAccount = false;
  bool loading = false;
  bool showPassword = false;
  String? error;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!CloudService.enabled) {
      widget.onDemo();
      return;
    }
    if (!(formKey.currentState?.validate() ?? false)) return;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      if (createAccount) {
        await CloudService.register(email.text.trim(), password.text, name: name.text.trim());
      } else {
        await CloudService.signIn(email.text.trim(), password.text);
      }
      if (mounted) widget.onAuthenticated(createAccount);
    } catch (e) {
      if (mounted) setState(() => error = CloudService.friendlyError(e));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(26, 30, 26, 30),
            children: [
              const BrandMark(),
              const SizedBox(height: 22),
              Text(
                createAccount ? 'Creá tu cuenta' : '¿Auto o Moto?',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.navy, letterSpacing: -.5),
              ),
              const SizedBox(height: 6),
              Text(
                createAccount ? 'Tus vehículos y viajes, guardados en la nube.' : 'Iniciá sesión para continuar',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 28),
              if (createAccount) ...[
                AppTextField(
                  controller: name,
                  label: 'Tu nombre',
                  icon: Icons.person_outline_rounded,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Decinos cómo te llamás' : null,
                ),
                const SizedBox(height: 12),
              ],
              AppTextField(
                controller: email,
                label: 'Correo electrónico',
                icon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                validator: (v) => (v == null || !v.contains('@')) ? 'Ingresá un correo válido' : null,
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: password,
                label: 'Contraseña',
                icon: Icons.lock_outline_rounded,
                obscureText: !showPassword,
                validator: (v) => (v == null || v.length < 6) ? 'Mínimo 6 caracteres' : null,
                suffix: IconButton(
                  icon: Icon(showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppColors.muted),
                  onPressed: () => setState(() => showPassword = !showPassword),
                ),
              ),
              if (createAccount) ...[
                const SizedBox(height: 12),
                AppTextField(
                  controller: confirm,
                  label: 'Confirmar contraseña',
                  icon: Icons.lock_outline_rounded,
                  obscureText: !showPassword,
                  validator: (v) => v != password.text ? 'Las contraseñas no coinciden' : null,
                ),
              ],
              if (!createAccount)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(builder: (_) => ForgotPasswordScreen(initialEmail: email.text)),
                    ),
                    child: const Text('¿Olvidaste tu contraseña?'),
                  ),
                )
              else
                const SizedBox(height: 16),
              if (error != null) ...[
                InfoBanner(icon: Icons.error_outline_rounded, text: error!, color: AppColors.red),
                const SizedBox(height: 12),
              ],
              if (!CloudService.enabled) ...[
                const InfoBanner(
                  icon: Icons.cloud_off_rounded,
                  text: 'Firebase no está configurado: vas a entrar en modo demostración.',
                  color: AppColors.orange,
                ),
                const SizedBox(height: 12),
              ],
              loading
                  ? const Center(child: Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator()))
                  : FilledButton(
                      onPressed: submit,
                      child: Text(createAccount ? 'Registrarme' : 'Iniciar sesión'),
                    ),
              const SizedBox(height: 18),
              Row(
                children: const [
                  Expanded(child: Divider(color: AppColors.line)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Text('o', style: TextStyle(color: AppColors.muted)),
                  ),
                  Expanded(child: Divider(color: AppColors.line)),
                ],
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: widget.onDemo,
                icon: const Icon(Icons.explore_outlined),
                label: const Text('Explorar demo sin cuenta'),
              ),
              const SizedBox(height: 14),
              TextButton(
                onPressed: () => setState(() {
                  createAccount = !createAccount;
                  error = null;
                }),
                child: Text(createAccount ? 'Ya tengo una cuenta · Iniciar sesión' : '¿No tenés cuenta? Registrate'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 04 · Recuperar contraseña.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialEmail = ''});
  final String initialEmail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  late final email = TextEditingController(text: widget.initialEmail);
  bool sent = false;
  bool loading = false;
  String? error;

  @override
  void dispose() {
    email.dispose();
    super.dispose();
  }

  Future<void> send() async {
    final mail = email.text.trim();
    if (!mail.contains('@')) {
      setState(() => error = 'Ingresá un correo válido.');
      return;
    }
    if (!CloudService.enabled) {
      setState(() => error = 'Disponible cuando Firebase está configurado.');
      return;
    }
    setState(() {
      loading = true;
      error = null;
    });
    try {
      await CloudService.sendPasswordReset(mail);
      if (mounted) setState(() => sent = true);
    } catch (e) {
      if (mounted) setState(() => error = CloudService.friendlyError(e));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(26, 10, 26, 30),
        children: [
          Container(
            width: 96,
            height: 96,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: AppColors.blueSoft, shape: BoxShape.circle),
            child: Icon(sent ? Icons.mark_email_read_rounded : Icons.lock_reset_rounded, size: 46, color: AppColors.blue),
          ),
          const SizedBox(height: 22),
          Text(sent ? 'Revisá tu correo' : 'Recuperar contraseña',
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.navy)),
          const SizedBox(height: 8),
          Text(
            sent
                ? 'Te enviamos un enlace a ${email.text.trim()} para crear una contraseña nueva. Si no lo ves, mirá en spam.'
                : 'Ingresá el correo de tu cuenta y te enviamos un enlace para crear una contraseña nueva.',
            style: const TextStyle(color: AppColors.muted, height: 1.45),
          ),
          const SizedBox(height: 24),
          if (!sent) ...[
            AppTextField(controller: email, label: 'Correo electrónico', icon: Icons.mail_outline_rounded, keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 14),
            if (error != null) ...[
              InfoBanner(icon: Icons.error_outline_rounded, text: error!, color: AppColors.red),
              const SizedBox(height: 14),
            ],
            loading
                ? const Center(child: CircularProgressIndicator())
                : FilledButton(onPressed: send, child: const Text('Enviar enlace')),
          ] else
            FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Volver a iniciar sesión')),
        ],
      ),
    );
  }
}

/// 05 · Cuenta creada con éxito.
class AccountCreatedScreen extends StatelessWidget {
  const AccountCreatedScreen({super.key, required this.name, required this.onContinue});
  final String name;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 120,
                height: 120,
                decoration: const BoxDecoration(color: AppColors.greenSoft, shape: BoxShape.circle),
                child: const Icon(Icons.check_circle_rounded, color: AppColors.green, size: 72),
              ),
              const SizedBox(height: 28),
              const Text('¡Cuenta creada con éxito!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.navy)),
              const SizedBox(height: 10),
              Text(
                'Bienvenido/a, $name. Ahora cargá tu auto y tu moto para empezar a comparar el costo real de tus viajes.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, height: 1.45),
              ),
              const Spacer(),
              FilledButton(onPressed: onContinue, child: const Text('Continuar')),
            ],
          ),
        ),
      ),
    );
  }
}

/// 06 · Verificación del correo electrónico.
class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key, required this.email, required this.onContinue});
  final String email;
  final VoidCallback onContinue;

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  bool checking = false;

  @override
  void initState() {
    super.initState();
    CloudService.sendVerification().catchError((_) {});
  }

  Future<void> check() async {
    setState(() => checking = true);
    final ok = await CloudService.refreshVerified().catchError((_) => false);
    if (!mounted) return;
    setState(() => checking = false);
    if (ok) {
      widget.onContinue();
    } else {
      showMessage(context, 'Todavía no está verificado. Abrí el enlace del correo.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 120,
                height: 120,
                decoration: const BoxDecoration(color: AppColors.blueSoft, shape: BoxShape.circle),
                child: const Icon(Icons.mark_email_unread_rounded, color: AppColors.blue, size: 60),
              ),
              const SizedBox(height: 28),
              const Text('Verificá tu correo',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.navy)),
              const SizedBox(height: 10),
              Text(
                'Te enviamos un enlace a ${widget.email}. Abrilo para confirmar que el correo es tuyo.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, height: 1.45),
              ),
              const SizedBox(height: 14),
              TextButton(
                onPressed: () async {
                  await CloudService.sendVerification().catchError((_) {});
                  if (context.mounted) showMessage(context, 'Correo reenviado.');
                },
                child: const Text('Reenviar correo'),
              ),
              const Spacer(),
              checking
                  ? const CircularProgressIndicator()
                  : FilledButton(onPressed: check, child: const Text('Ya lo verifiqué')),
              const SizedBox(height: 8),
              TextButton(onPressed: widget.onContinue, child: const Text('Hacerlo más tarde')),
            ],
          ),
        ),
      ),
    );
  }
}
