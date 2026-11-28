import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/state/session_controller.dart';
import '../../core/state/tenant_controller.dart';
import '../../core/widgets/common.dart';

class SignupView extends StatefulWidget {
  const SignupView({super.key});

  @override
  State<SignupView> createState() => _SignupViewState();
}

class _SignupViewState extends State<SignupView> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _hide = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final err = await context.read<SessionController>().signUp(
          name: _name.text.trim(),
          email: _email.text,
          phone: _phone.text.trim(),
          password: _password.text,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) {
      showToast(context, err, error: true);
    } else {
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.watch<TenantController>().restaurant;
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: MaxWidth(
            width: 440,
            child: Form(
              key: _form,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text('Create account',
                    style: t.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text('Order from ${r?.name ?? 'your favourite restaurant'} in a few taps.',
                    style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.6))),
                const SizedBox(height: 28),
                Field(controller: _name, label: 'Full name', icon: Icons.person_outline,
                    textInputAction: TextInputAction.next, validator: (v) => requiredField(v, 'Name')),
                Field(controller: _email, label: 'Email', icon: Icons.mail_outline,
                    keyboard: TextInputType.emailAddress, textInputAction: TextInputAction.next,
                    validator: validEmail),
                Field(controller: _phone, label: 'Phone number', icon: Icons.phone_outlined,
                    keyboard: TextInputType.phone, textInputAction: TextInputAction.next,
                    validator: (v) => (v == null || v.trim().length < 7) ? 'Enter a valid phone number' : null),
                Field(
                  controller: _password,
                  label: 'Password',
                  icon: Icons.lock_outline,
                  obscure: _hide,
                  validator: validPassword,
                  onSubmitted: (_) => _submit(),
                  suffix: IconButton(
                    icon: Icon(_hide ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _hide = !_hide),
                  ),
                ),
                const SizedBox(height: 8),
                BusyButton(label: 'Create account', busy: _busy, onPressed: _submit),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
