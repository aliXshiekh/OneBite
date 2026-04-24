import 'package:flutter/material.dart';
import 'package:onebite/Resources/AppColors.dart';
import 'package:onebite/ViewModels/notification_viewModel.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class NotificationView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<NotificationViewModel>(context);

    return Scaffold(
      backgroundColor: MyColors.background,
      appBar: AppBar(
        title: const Text('Notifications', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: MyColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all, color: Colors.white),
            onPressed: () => viewModel.markAllasRead(),
            tooltip: "Mark all as read",
          ),
        ],
      ),
      body: StreamBuilder(
        stream: viewModel.notificationsStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final notifications = snapshot.data!;

          if (notifications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_off_outlined, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text("No notifications yet!", style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final n = notifications[index];
              return Dismissible(
                key: Key(n.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  color: Colors.red,
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (direction) {
                  // Optional: Add delete logic in ViewModel
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: n.isRead ? Colors.white : MyColors.primary.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: n.isRead ? Colors.grey[200]! : MyColors.primary.withOpacity(0.2)),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: n.isRead ? Colors.grey[100] : MyColors.primary.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        n.type == 'StatusUpdate' ? Icons.delivery_dining : Icons.notifications_active,
                        color: n.isRead ? Colors.grey : MyColors.primary,
                        size: 24,
                      ),
                    ),
                    title: Text(n.title, style: TextStyle(fontSize: 16, fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w900, color: MyColors.primary)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(n.body, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                        const SizedBox(height: 8),
                        Text(DateFormat('MMM dd, hh:mm a').format(n.timestamp), style: TextStyle(color: Colors.grey[400], fontSize: 11)),
                      ],
                    ),
                    onTap: () => viewModel.markAsRead(n.id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
