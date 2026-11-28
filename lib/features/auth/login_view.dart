import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/brand/app_brand.dart';
import '../../core/brand/build_config.dart';
import '../../core/state/session_controller.dart';
import '../../core/state/tenant_controller.dart';
import '../../core/widgets/common.dart';
import '../admin/web_skin.dart';
import 'rider_login_view.dart';
import 'signup_view.dart';

/// Email sign-in. Customers see the restaurant's branding; [staffOnly]
/// is used by restaurant owners, riders and the web admin panel.
class LoginView extends StatefulWidget {
  const LoginView({super.key, this.staffOnly = false});
  final bool staffOnly;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  bool _busy = false;
  bool _hide = true;
  bool _setupMode = false; // first-time platform owner setup (web panel)

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final s = context.read<SessionController>();
    final err = _setupMode
        ? await s.setupPlatform(
            name: _name.text.trim(),
            email: _email.text,
            password: _password.text,
          )
        : await s.signIn(_email.text, _password.text);
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) showToast(context, err, error: true);
  }

  Future<void> _forgot() async {
    final email = _email.text.trim();
    if (validEmail(email) != null) {
      showToast(context, 'Enter your email above first', error: true);
      return;
    }
    final err = await context.read<SessionController>().resetPassword(email);
    if (!mounted) return;
    showToast(
      context,
      err ?? 'Password reset link sent to $email',
      error: err != null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    // When signed in from a pushed route, return to the root which re-routes.
    if (session.signedIn && Navigator.of(context).canPop()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
      });
    }

    final r = context.watch<TenantController>().restaurant;
    final t = Theme.of(context);
    final staff = widget.staffOnly;

    final split = staff && MediaQuery.sizeOf(context).width >= 940;

    final panel = SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: MaxWidth(
            width: 440,
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 92,
                      height: 92,
                      decoration: BoxDecoration(
                        color: t.colorScheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(26),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: (r != null && r.logoUrl.isNotEmpty && !staff)
                          ? NetImage(r.logoUrl)
                          : staff
                              ? Padding(padding: const EdgeInsets.all(18), child: BrandMark(size: 56, color: t.colorScheme.primary))
                              : Icon(Icons.lunch_dining_rounded, size: 46, color: t.colorScheme.primary),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    _setupMode
                        ? 'Set up your platform'
                        : staff
                        ? 'Staff sign in'
                        : 'Welcome to ${r?.name ?? AppBrand.name}',
                    textAlign: TextAlign.center,
                    style: t.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _setupMode
                        ? 'Create the platform owner account. This can only be done once.'
                        : staff
                        ? 'Restaurant owners and the platform team sign in here.'
                        : (r?.tagline.isNotEmpty ?? false)
                        ? r!.tagline
                        : 'Sign in to order your favourite food.',
                    textAlign: TextAlign.center,
                    style: t.textTheme.bodyMedium?.copyWith(
                      color: t.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 32),
                  if (_setupMode)
                    Field(
                      controller: _name,
                      label: 'Your name',
                      icon: Icons.person_outline,
                      validator: (v) => requiredField(v, 'Name'),
                    ),
                  Field(
                    controller: _email,
                    label: 'Email',
                    icon: Icons.mail_outline,
                    keyboard: TextInputType.emailAddress,
                    validator: validEmail,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                  ),
                  Field(
                    controller: _password,
                    label: 'Password',
                    icon: Icons.lock_outline,
                    obscure: _hide,
                    validator: validPassword,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    autofillHints: const [AutofillHints.password],
                    suffix: IconButton(
                      icon: Icon(
                        _hide
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () => setState(() => _hide = !_hide),
                    ),
                  ),
                  if (!_setupMode)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _forgot,
                        child: const Text('Forgot password?'),
                      ),
                    ),
                  const SizedBox(height: 8),
                  BusyButton(
                    label: _setupMode ? 'Create owner account' : 'Sign in',
                    busy: _busy,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 16),
                  if (!staff)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account?",
                          style: t.textTheme.bodyMedium,
                        ),
                        TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SignupView(),
                            ),
                          ),
                          child: const Text('Sign up'),
                        ),
                      ],
                    ),
                  if (staff && kIsWeb && !_setupMode)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Text('OR', style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.5))),
                        ),
                        const Expanded(child: Divider()),
                      ]),
                    ),
                  if (staff && kIsWeb)
                    TextButton(
                      onPressed: () => setState(() => _setupMode = !_setupMode),
                      child: Text(
                        _setupMode
                            ? 'Back to sign in'
                            : 'First time? Set up the platform',
                      ),
                    ),
                  if (staff && !kIsWeb)
                    TextButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RiderLoginView(),
                        ),
                      ),
                      icon: const Icon(Icons.two_wheeler_rounded),
                      label: const Text('Rider? Sign in with phone'),
                    ),
                  if (!staff && !BuildConfig.isDedicated)
                    TextButton(
                      onPressed: () => context.read<TenantController>().leave(),
                      child: const Text('Switch restaurant'),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (split) {
      final pc = t.colorScheme.primary;
      return Scaffold(
        body: Stack(children: [
          Positioned(
            top: -150,
            right: -110,
            child: IgnorePointer(
              child: Container(
                width: 340,
                height: 340,
                decoration: BoxDecoration(shape: BoxShape.circle, gradient: Skin.gradient(pc)),
              ),
            ),
          ),
          Positioned(
            bottom: 30,
            left: 330,
            child: IgnorePointer(child: Icon(Icons.storefront_rounded, size: 400, color: pc.withValues(alpha: 0.045))),
          ),
          Positioned.fill(
            child: Row(
          children: [
            const Expanded(flex: 11, child: StaffHero()),
            Expanded(
              flex: 10,
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: DecoratedBox(decoration: softCard(context, radius: 36), child: panel),
              ),
            ),
          ],
        ),
          ),
        ]),
      );
    }
    return Scaffold(
      appBar: Navigator.of(context).canPop() ? AppBar() : null,
      body: panel,
    );
  }
}

/// Brand panel shown beside the staff sign-in form on wide screens.
class StaffHero extends StatelessWidget {
  const StaffHero({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final brand = t.colorScheme.primary;
    final ink = t.colorScheme.onSurface;
    Widget point(IconData i, String title, String text) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: brand.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(14)),
              child: Icon(i, color: brand, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: TextStyle(color: ink, fontWeight: FontWeight.w800, fontSize: 15.5)),
                const SizedBox(height: 2),
                Text(text, style: TextStyle(color: ink.withValues(alpha: 0.62), height: 1.4, fontSize: 14)),
              ]),
            ),
          ]),
        );

    return Stack(children: [
      Positioned(left: 0, bottom: 0, child: WaveCorner(color: brand, width: 560, height: 230)),
      SafeArea(
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: IntrinsicHeight(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(72, 48, 40, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: Skin.gradient(brand),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [BoxShadow(color: brand.withValues(alpha: 0.35), blurRadius: 14, offset: const Offset(0, 5))],
                      ),
                      child: const Padding(padding: EdgeInsets.all(8), child: BrandMark(size: 32, color: Colors.white)),
                    ),
                    const SizedBox(width: 12),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(AppBrand.name, style: TextStyle(color: ink, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.3)),
                      Text('Platform Console', style: TextStyle(color: ink.withValues(alpha: 0.6), fontSize: 12.5)),
                    ]),
                  ]),
                  const SizedBox(height: 56),
                  Text.rich(
                    TextSpan(children: [
                      const TextSpan(text: 'Run your restaurant\nfrom one '),
                      TextSpan(text: 'calm console.', style: TextStyle(color: brand)),
                    ]),
                    style: TextStyle(color: ink, fontSize: 44, height: 1.12, fontWeight: FontWeight.w800, letterSpacing: -1.2),
                  ),
                  const SizedBox(height: 16),
                  Text("Orders, menu, riders and pricing - live, in sync with your customers' phones.",
                      style: TextStyle(color: ink.withValues(alpha: 0.65), fontSize: 16.5, height: 1.5)),
                  const SizedBox(height: 32),
                  point(Icons.bolt_rounded, 'Real-time orders', 'New orders appear the second a customer taps Place order.'),
                  point(Icons.tune_rounded, 'Your rules, instantly', 'Delivery fee, discount, tax and minimum order apply to every new order.'),
                  point(Icons.two_wheeler_rounded, 'Riders in one tap', 'Assign a rider and follow every delivery to the door.'),
                  const Spacer(),
                  Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Text('(c) ${DateTime.now().year} ${AppBrand.name}', style: TextStyle(color: ink.withValues(alpha: 0.45), fontSize: 12)),
                    ),
                    const Spacer(),
                    Transform.translate(offset: const Offset(0, 0), child: const FoodArt(name: 'burger', size: 270)),
                  ]),
                ]),
              ),
            ),
          ),
        ),
      ),
    ),
    ]);
  }
}
