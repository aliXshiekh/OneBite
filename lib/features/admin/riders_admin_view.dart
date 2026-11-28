import 'package:flutter/material.dart';

import 'admin_ui.dart';

import '../../core/widgets/common.dart';
import '../../data/repos/misc_repos.dart';

/// Riders are registered here by phone number. They then sign in with an SMS
/// code in the mobile app and become available for dispatch.
class RidersAdminView extends StatefulWidget {
  const RidersAdminView({super.key});

  @override
  State<RidersAdminView> createState() => _RidersAdminViewState();
}

class _RidersAdminViewState extends State<RidersAdminView> {
  final _repo = RiderRepo();
  late final Stream<List<Rider>> _stream = _repo.watch();

  Future<void> _add() async {
    final name = TextEditingController();
    final phone = TextEditingController(text: '+92');
    final key = GlobalKey<FormState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add rider'),
        content: SizedBox(
          width: 380,
          child: Form(
            key: key,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Field(
                  controller: name,
                  label: 'Rider name',
                  icon: Icons.person_outline,
                  validator: (v) => requiredField(v, 'Name'),
                ),
                Field(
                  controller: phone,
                  label: 'Phone (with country code)',
                  icon: Icons.phone_outlined,
                  keyboard: TextInputType.phone,
                  validator: (v) =>
                      RegExp(
                        r'^\+\d{8,15}$',
                      ).hasMatch((v ?? '').replaceAll(RegExp(r'[\s-]'), ''))
                      ? null
                      : 'Use the format +923001234567',
                ),
                const Text(
                  'The rider signs in to the app with this number using an SMS code.',
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
            onPressed: () {
              if (key.currentState!.validate()) Navigator.pop(ctx, true);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final number = phone.text.replaceAll(RegExp(r'[\s-]'), '');
    try {
      await _repo.add(number, name.text.trim());
      if (mounted) showToast(context, 'Rider added');
    } catch (_) {
      if (mounted)
        showToast(
          context,
          'Could not add rider. The number may belong to another restaurant.',
          error: true,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add rider'),
      ),
      body: StreamBuilder<List<Rider>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) return ErrorView(snap.error);
          if (!snap.hasData) return const Loading();
          final riders = snap.data!;
          if (riders.isEmpty) {
            return EmptyView(
              icon: Icons.two_wheeler_rounded,
              title: 'No riders yet',
              message:
                  'Add your delivery riders by phone number so you can dispatch orders to them.',
            );
          }
          return MaxWidth(
            width: 1240,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(28, 28, 28, 100),
              itemCount: riders.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, idx) {
                if (idx == 0) {
                  return const PageHeader(
                    title: 'Riders',
                    subtitle:
                        'Riders sign in to the phone app with their number and receive the orders you assign.',
                  );
                }
                final r = riders[idx - 1];
                final joined = r.uid.isNotEmpty;
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: t.colorScheme.primary.withValues(
                        alpha: 0.12,
                      ),
                      child: Icon(
                        Icons.two_wheeler_rounded,
                        color: t.colorScheme.primary,
                      ),
                    ),
                    title: Text(
                      r.name.isEmpty ? r.phone : r.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${r.phone}\n${joined ? (r.isActive ? 'Active' : 'Disabled') : 'Waiting for first sign-in'}',
                    ),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Switch(
                          value: r.isActive,
                          onChanged: (v) => _repo.setActive(r.phone, v),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            color: t.colorScheme.error,
                          ),
                          onPressed: () async {
                            if (await confirm(
                              context,
                              'Remove ${r.name}?',
                              'They will no longer be able to sign in as a rider.',
                              action: 'Remove',
                              danger: true,
                            )) {
                              try {
                                await _repo.remove(r.phone);
                              } catch (_) {
                                if (context.mounted)
                                  showToast(
                                    context,
                                    'Could not remove rider',
                                    error: true,
                                  );
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
