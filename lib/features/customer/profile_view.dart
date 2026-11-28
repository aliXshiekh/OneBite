import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/brand/build_config.dart';
import '../../core/state/session_controller.dart';
import '../../core/state/tenant_controller.dart';
import '../../core/state/theme_controller.dart';
import '../../core/util/image_upload.dart';
import '../../core/widgets/common.dart';
import 'favorites_view.dart';
import 'notifications_view.dart';
import 'order_tracking_view.dart' show callNumber;

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  bool _uploading = false;

  Future<void> _changePhoto() async {
    final session = context.read<SessionController>();
    setState(() => _uploading = true);
    try {
      final url = await ImageUpload.pickAndUpload();
      if (url != null) await session.updateProfile(photoUrl: url);
    } catch (e) {
      if (mounted) showToast(context, '$e', error: true);
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _edit() async {
    final u = context.read<SessionController>().user!;
    final name = TextEditingController(text: u.name);
    final phone = TextEditingController(text: u.phone);
    final address = TextEditingController(text: u.address);
    final key = GlobalKey<FormState>();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Form(
          key: key,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Edit profile',
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 20),
            Field(controller: name, label: 'Full name', icon: Icons.person_outline,
                validator: (v) => requiredField(v, 'Name')),
            Field(controller: phone, label: 'Phone', icon: Icons.phone_outlined, keyboard: TextInputType.phone),
            Field(controller: address, label: 'Default address', icon: Icons.location_on_outlined, maxLines: 2),
            FilledButton(
              onPressed: () {
                if (key.currentState!.validate()) Navigator.pop(ctx, true);
              },
              child: const Text('Save'),
            ),
          ]),
        ),
      ),
    );
    if (ok == true && mounted) {
      final err = await context.read<SessionController>().updateProfile(
          name: name.text.trim(), phone: phone.text.trim(), address: address.text.trim());
      if (mounted) showToast(context, err ?? 'Profile updated', error: err != null);
    }
  }

  Future<void> _changePassword() async {
    final current = TextEditingController();
    final next = TextEditingController();
    final key = GlobalKey<FormState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change password'),
        content: Form(
          key: key,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Field(controller: current, label: 'Current password', obscure: true, validator: validPassword),
            Field(controller: next, label: 'New password', obscure: true, validator: validPassword),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
            onPressed: () {
              if (key.currentState!.validate()) Navigator.pop(ctx, true);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      final err = await context.read<SessionController>().changePassword(current.text, next.text);
      if (mounted) showToast(context, err ?? 'Password updated', error: err != null);
    }
  }

  Future<void> _delete() async {
    final pw = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete account?'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('This permanently removes your account and cannot be undone. Enter your password to confirm.'),
          const SizedBox(height: 16),
          TextField(controller: pw, obscureText: true, decoration: const InputDecoration(labelText: 'Password')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(
                minimumSize: const Size(96, 44), backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      final err = await context.read<SessionController>().deleteAccount(pw.text);
      if (err != null && mounted) showToast(context, err, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = context.watch<SessionController>().user;
    final r = context.watch<TenantController>().restaurant!;
    final theme = context.watch<ThemeController>();
    final t = Theme.of(context);
    if (u == null) return const Loading();

    Widget tile(IconData icon, String title, VoidCallback onTap, {String? sub, Color? color}) => ListTile(
          leading: Icon(icon, color: color),
          title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: color)),
          subtitle: sub == null ? null : Text(sub),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: onTap,
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: MaxWidth(
        width: 720,
        child: ListView(padding: const EdgeInsets.all(20), children: [
          Center(
            child: Stack(children: [
              CircleAvatar(
                radius: 52,
                backgroundColor: t.colorScheme.primary.withValues(alpha: 0.14),
                backgroundImage: u.photoUrl.isEmpty ? null : NetworkImage(u.photoUrl),
                child: u.photoUrl.isEmpty
                    ? Text(u.name.isEmpty ? '?' : u.name[0].toUpperCase(),
                        style: t.textTheme.headlineMedium
                            ?.copyWith(color: t.colorScheme.primary, fontWeight: FontWeight.w800))
                    : null,
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: t.colorScheme.primary,
                  child: _uploading
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: t.colorScheme.onPrimary))
                      : IconButton(
                          padding: EdgeInsets.zero,
                          icon: Icon(Icons.camera_alt_rounded, size: 18, color: t.colorScheme.onPrimary),
                          onPressed: _changePhoto),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          Center(child: Text(u.name.isEmpty ? 'Your name' : u.name,
              style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800))),
          Center(child: Text(u.email, style: t.textTheme.bodyMedium)),
          const SizedBox(height: 20),
          Card(child: Column(children: [
            tile(Icons.person_outline_rounded, 'Edit profile', _edit,
                sub: u.phone.isEmpty ? 'Add your phone and address' : u.phone),
            const Divider(),
            tile(Icons.favorite_border_rounded, 'Favourites', () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const FavoritesView()))),
            const Divider(),
            tile(Icons.notifications_none_rounded, 'Notifications', () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const NotificationsView()))),
          ])),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Appearance', style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode_outlined), label: Text('Light')),
                    ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode_outlined), label: Text('Dark')),
                    ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.brightness_auto_outlined), label: Text('Auto')),
                  ],
                  selected: {theme.mode},
                  onSelectionChanged: (s) => theme.setMode(s.first),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          Card(child: Column(children: [
            if (r.phone.isNotEmpty) ...[
              tile(Icons.support_agent_rounded, 'Contact ${r.name}', () => callNumber(context, r.phone), sub: r.phone),
              const Divider(),
            ],
            if (!BuildConfig.isDedicated) ...[
            tile(Icons.swap_horiz_rounded, 'Switch restaurant', () async {
              final s = context.read<SessionController>();
              final tenant = context.read<TenantController>();
              if (await confirm(context, 'Switch restaurant?', 'You will be signed out and can choose another restaurant.')) {
                await s.signOut();
                await tenant.leave();
              }
            }),
            const Divider(),
            ],
            tile(Icons.lock_outline_rounded, 'Change password', _changePassword),
          ])),
          const SizedBox(height: 16),
          Card(child: Column(children: [
            tile(Icons.logout_rounded, 'Sign out', () async {
              if (await confirm(context, 'Sign out?', 'You can sign back in any time.', action: 'Sign out')) {
                if (context.mounted) await context.read<SessionController>().signOut();
              }
            }),
            const Divider(),
            tile(Icons.delete_outline_rounded, 'Delete account', _delete, color: t.colorScheme.error),
          ])),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }
}
