import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/models/chat.dart';
import '../../data/repos/misc_repos.dart';
import '../util/local_notifications.dart';

/// The signed-in user's notifications. New ones raise a system notification.
class InboxController extends ChangeNotifier {
  final _repo = NotificationRepo();
  StreamSubscription<List<AppNotification>>? _sub;
  String? _uid;
  final Set<String> _seen = {};
  bool _first = true;

  List<AppNotification> _items = const [];
  List<AppNotification> get items => _items;
  int get unread => _items.where((n) => !n.isRead).length;

  void bind(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _seen.clear();
    _first = true;
    _items = const [];
    if (uid == null) {
      notifyListeners();
      return;
    }
    LocalNotifications.init();
    _sub = _repo.watch(uid).listen((list) {
      for (final n in list) {
        final isNew = _seen.add(n.id);
        if (isNew && !_first && !n.isRead) {
          LocalNotifications.show(n.title, n.body);
        }
      }
      _first = false;
      _items = list;
      notifyListeners();
    }, onError: (_) {});
  }

  Future<void> markAllRead() async {
    if (_uid != null) await _repo.markAllRead(_uid!);
  }

  Future<void> markRead(String id) async {
    if (_uid != null) await _repo.markRead(_uid!, id);
  }

  Future<void> clear() async {
    if (_uid != null) await _repo.clear(_uid!);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
