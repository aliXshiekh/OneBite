import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/state/session_controller.dart';
import '../../core/widgets/common.dart';

/// Riders sign in with the phone number their restaurant registered.
class RiderLoginView extends StatefulWidget {
  const RiderLoginView({super.key});

  @override
  State<RiderLoginView> createState() => _RiderLoginViewState();
}

class _RiderLoginViewState extends State<RiderLoginView> {
  final _phone = TextEditingController(text: '+92');
  final _code = TextEditingController();
  bool _codeSent = false;
  bool _busy = false;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final phone = _phone.text.replaceAll(RegExp(r'[\s-]'), '');
    if (!RegExp(r'^\+\d{8,15}$').hasMatch(phone)) {
      showToast(context, 'Enter the number with country code, e.g. +923001234567', error: true);
      return;
    }
    setState(() => _busy = true);
    final err = await context.read<SessionController>().sendOtp(phone, () {
      if (mounted) setState(() => _codeSent = true);
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) showToast(context, err, error: true);
  }

  Future<void> _verify() async {
    if (_code.text.trim().length < 6) {
      showToast(context, 'Enter the 6-digit code', error: true);
      return;
    }
    setState(() => _busy = true);
    final err = await context.read<SessionController>().verifyRiderOtp(_code.text);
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
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: MaxWidth(
            width: 440,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Icon(Icons.two_wheeler_rounded, size: 56, color: t.colorScheme.primary),
              const SizedBox(height: 16),
              Text('Rider sign in',
                  style: t.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(
                _codeSent
                    ? 'Enter the code we sent to ${_phone.text}.'
                    : 'Use the phone number your restaurant added for you.',
                style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.6)),
              ),
              const SizedBox(height: 28),
              if (!_codeSent) ...[
                Field(controller: _phone, label: 'Phone number', icon: Icons.phone_outlined,
                    keyboard: TextInputType.phone),
                BusyButton(label: 'Send code', busy: _busy, onPressed: _send),
              ] else ...[
                Field(controller: _code, label: '6-digit code', icon: Icons.sms_outlined,
                    keyboard: TextInputType.number, onSubmitted: (_) => _verify()),
                BusyButton(label: 'Verify & sign in', busy: _busy, onPressed: _verify),
                TextButton(
                  onPressed: _busy ? null : () => setState(() => _codeSent = false),
                  child: const Text('Use a different number'),
                ),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}
