import 'package:flutter/material.dart';
import '../Models/NotificationModel.dart';
import '../Repositories/notification_repo.dart';
import '../Services/notification_service.dart';

class NotificationViewModel extends ChangeNotifier {
  final NotificationService _service = NotificationService();
  String? fcmToken;
  // from notification services
  Future<void> initNotifications() async {
    await _service.init();
    fcmToken = await _service.getToken();
    notifyListeners();
  }

  // from notification repo
  final NotificationRepo _repo = NotificationRepo();
  Stream<List<NotificationModel>> get notificationsStream => _repo.getNotifications();
  Future<void> markAsRead(String id) async {
    await _repo.markAsRead(id);
    notifyListeners();
  }

  int _unseencount=0;
  int get unseencount=>_unseencount;

  void listenToNotifications() {
    _repo.getNotifications().listen((list) {
      _unseencount = list.where((n) => !n.isRead).length;
      notifyListeners();
    });
  }
  Future<void>markAllasRead()async{
    await _repo.markAllAsRead();
    notifyListeners();
  }
}