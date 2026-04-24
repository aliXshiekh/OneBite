import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Models/OrderModel.dart';
import '../../ViewModels/order_viewModel.dart';
import '../../Resources/AppColors.dart';

class RiderOrdersView extends StatelessWidget {
  const RiderOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    final orderViewModel = Provider.of<OrderViewModel>(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: MyColors.background,
        appBar: AppBar(
          title: const Text("My Orders"),
          backgroundColor: MyColors.primary,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: "Assigned"),
              Tab(text: "Completed"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildOrdersList(context, orderViewModel.getRiderActiveOrders(), orderViewModel, true),
            _buildOrdersList(context, orderViewModel.getRiderCompletedOrders(), orderViewModel, false),
          ],
        ),
      ),
    );
  }

  Widget _buildOrdersList(BuildContext context, Stream<List<OrderModel>> stream, OrderViewModel viewModel, bool isActive) {
    return StreamBuilder<List<OrderModel>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        }
        final orders = snapshot.data ?? [];
        if (orders.isEmpty) {
          return Center(
            child: Text(
              isActive ? "No assigned orders yet" : "No completed orders yet",
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(15),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            return _buildOrderCard(context, orders[index], viewModel, isActive);
          },
        );
      },
    );
  }

  Widget _buildOrderCard(BuildContext context, OrderModel order, OrderViewModel viewModel, bool isActive) {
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
              statusBadge(order.status),
            ],
          ),
          const Divider(height: 25),
          Text("Customer: ${order.userName}"),
          Text("Phone: ${order.userPhone}"),
          Text("Address: ${order.deliveryInfo?['address']}"),
          const SizedBox(height: 10),
          Text(
            "Total: €${order.grandTotal.toStringAsFixed(2)}",
            style: TextStyle(color: MyColors.primary, fontWeight: FontWeight.bold),
          ),
          if (isActive) ...[
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MyColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () {
                      viewModel.stopLocationTracking(); // Stop tracking when order is complete
                      viewModel.completeOrder(order.orderId!);
                    },
                    child: const Text("Mark as Completed", style: TextStyle(color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: MyColors.primary),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () {
                      viewModel.startLocationTracking(order.orderId!);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Location sharing started")),
                      );
                    },
                    icon: const Icon(Icons.location_on, size: 16),
                    label: const Text("Share Location"),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  onPressed: () {
                    Navigator.pushNamed(context, 'chatScreen', arguments: {
                      'otherUserId': order.userId ?? '',
                      'otherUserName': order.userName ?? 'Customer',
                    });
                  },
                  icon: Icon(Icons.chat, color: MyColors.primary),
                ),
              ],
            ),
          ]
        ],
      ),
    );
  }

  Widget statusBadge(String status) {
    Color color = Colors.orange;
    String label = status;
    if (status == 'OutForDelivery') {
      color = Colors.purple;
      label = "In Transit";
    } else if (status == 'OrderDelivered') {
      color = Colors.green;
      label = "Delivered";
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}
