import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Models/OrderModel.dart';
import '../../Resources/AppColors.dart';
import '../../ViewModels/order_viewModel.dart';
import 'package:intl/intl.dart';

class RiderCompletedOrdersView extends StatelessWidget {
  const RiderCompletedOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    final orderViewModel = Provider.of<OrderViewModel>(context);

    return Scaffold(
      backgroundColor: MyColors.background,
      appBar: AppBar(
        title: const Text("Completed Orders"),
        backgroundColor: MyColors.primary,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<OrderModel>>(
        stream: orderViewModel.getRiderCompletedOrders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No completed orders yet"));
          }
          final orders = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return _buildOrderCard(order);
            },
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Order #${order.orderId?.substring(0, 8).toUpperCase()}",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Text(
                DateFormat('dd MMM, hh:mm a').format(DateTime.parse(order.createdAt!)),
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
          const Divider(height: 20),
          Text("Customer: ${order.userName}", style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 5),
          Text("Address: ${order.userAddress}", style: TextStyle(color: Colors.grey[600], fontSize: 14)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Total: €${order.grandTotal.toStringAsFixed(2)}", style: TextStyle(color: MyColors.primary, fontWeight: FontWeight.bold)),
              const Text("Delivered ✅", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}
