import 'package:flutter/material.dart';
import 'package:onebite/Models/OrderModel.dart';
import 'package:onebite/Models/userModel.dart';
import 'package:onebite/ViewModels/order_viewModel.dart';
import 'package:onebite/Views/admin/admin_theme.dart';
import 'package:provider/provider.dart';

class ActiveOrdersView extends StatelessWidget {
  const ActiveOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    final orderViewModel = Provider.of<OrderViewModel>(context);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AdminColors.bg,
        appBar: AppBar(
          backgroundColor: AdminColors.bg,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: AdminColors.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Order Management',
            style: TextStyle(
              color: AdminColors.textPrimary,
              fontWeight: FontWeight.w900,
              fontSize: 22,
            ),
          ),
          bottom: TabBar(
            labelColor: AdminColors.accent1,
            unselectedLabelColor: AdminColors.textSecondary,
            indicatorColor: AdminColors.accent1,
            tabs: [
              Tab(text: 'New Orders'),
              Tab(text: 'Preparing'),
              Tab(text: 'Completed'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildOrdersList(context, orderViewModel.getNewOrders(), orderViewModel, 'New'),
            _buildOrdersList(context, orderViewModel.getPreparingOrders(), orderViewModel, 'Preparing'),
            _buildOrdersList(context, orderViewModel.getCompletedOrders(), orderViewModel, 'Completed'),
          ],
        ),
      ),
    );
  }

  Widget _buildOrdersList(BuildContext context, Stream<List<OrderModel>> stream, OrderViewModel viewModel, String tabType) {
    return StreamBuilder<List<OrderModel>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator(color: AdminColors.accent1));
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error loading orders: ${snapshot.error}', style: TextStyle(color: Colors.red), textAlign: TextAlign.center,));
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Text(
              'No $tabType orders',
              style: TextStyle(color: AdminColors.textSecondary, fontSize: 16),
            ),
          );
        }

        final orders = snapshot.data!;

        return ListView.builder(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 30),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            return _buildAdminOrderCard(context, orders[index], viewModel, tabType);
          },
        );
      },
    );
  }

  Widget _buildAdminOrderCard(BuildContext context, OrderModel order, OrderViewModel viewModel, String tabType) {
    final statusData = _getStatusData(order.status);

    return Container(
      margin: EdgeInsets.only(bottom: 14),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AdminColors.border),
        boxShadow: [
          BoxShadow(
            color: AdminColors.accent1.withOpacity(0.06),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order #${_shortId(order.orderId)}',
                    style: TextStyle(
                      color: AdminColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    order.userName ?? 'Customer',
                    style: TextStyle(color: AdminColors.textSecondary, fontSize: 13),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusData['color'].withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusData['color'].withOpacity(0.3)),
                ),
                child: Text(
                  statusData['label'],
                  style: TextStyle(
                    color: statusData['color'],
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          Divider(height: 24, color: AdminColors.border),
          Text(
            'Items: ${order.items.length} (${order.items.map((e) => e['itemName']).join(', ')})',
            style: TextStyle(color: AdminColors.textPrimary, fontSize: 13),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 8),
          Text(
            'Total: €${order.grandTotal.toStringAsFixed(2)}',
            style: TextStyle(color: AdminColors.accent2, fontSize: 14, fontWeight: FontWeight.w800),
          ),
          if (tabType != 'Completed') ...[
            SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminColors.accent1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () {
                  if (order.status == 'BeingPrepared' || order.status == 'preparing') {
                    _showDeliveryAssignmentDialog(context, order, viewModel);
                  } else {
                    viewModel.advanceOrderStatus(order.orderId!, order.status);
                  }
                },
                child: Text(
                  _getNextActionText(order.status),
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ]
        ],
      ),
    );
  }

  String _getNextActionText(String status) {
    if (status == 'OrderPlaced' || status == 'pending') return 'Start Cooking (Move to Preparing)';
    if (status == 'BeingPrepared' || status == 'preparing') return 'Assign Rider & Deliver';
    return 'Update Status';
  }

  Map<String, dynamic> _getStatusData(String status) {
    switch (status) {
      case 'OrderPlaced':
        return {'label': 'Waiting', 'color': Color(0xFFFFB300)};
      case 'BeingPrepared':
        return {'label': 'Cooking', 'color': Color(0xFF2196F3)};
      case 'OutForDelivery':
        return {'label': 'Out for Delivery', 'color': Color(0xFF9C27B0)};
      case 'OrderDelivered':
        return {'label': 'Completed', 'color': Color(0xFF4CAF50)};
      case 'cancelled':
        return {'label': 'Cancelled', 'color': Colors.red};
      default:
        return {'label': 'Waiting', 'color': Color(0xFFFFB300)};
    }
  }

  String _shortId(String? id) =>
      id != null && id.length >= 8 ? id.substring(0, 8).toUpperCase() : (id ?? '--------').toUpperCase();

  void _showDeliveryAssignmentDialog(BuildContext context, OrderModel order, OrderViewModel viewModel) {
    UserModel? selectedRider;
    TextEditingController nameController = TextEditingController();
    TextEditingController phoneController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: AdminColors.surface,
          title: Text(
            'Assign Delivery Person',
            style: TextStyle(color: AdminColors.textPrimary, fontWeight: FontWeight.bold),
          ),
          content: StatefulBuilder(
            builder: (context, setState) {
              return FutureBuilder<List<UserModel>>(
                future: viewModel.getRiders(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return SizedBox(height: 100, child: Center(child: CircularProgressIndicator(color: AdminColors.accent1)));
                  }
                  final riders = snapshot.data ?? [];

                  return SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Select Registered Rider:', style: TextStyle(color: AdminColors.textSecondary, fontSize: 13)),
                        SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: AdminColors.border),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<UserModel>(
                              isExpanded: true,
                              hint: Text('Choose a rider...', style: TextStyle(color: AdminColors.textSecondary)),
                              value: selectedRider,
                              items: riders.map((rider) {
                                return DropdownMenuItem<UserModel>(
                                  value: rider,
                                  child: Text('${rider.name} (${rider.phone})', style: TextStyle(color: AdminColors.textPrimary)),
                                );
                              }).toList(),
                              onChanged: (selected) {
                                if (selected != null) {
                                  setState(() {
                                    selectedRider = selected;
                                    nameController.text = selected.name!;
                                    phoneController.text = selected.phone!;
                                  });
                                }
                              },
                            ),
                          ),
                        ),
                        SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(child: Divider(color: AdminColors.border)),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              child: Text('OR TYPE CUSTOM', style: TextStyle(color: AdminColors.textSecondary, fontSize: 10, fontWeight: FontWeight.bold)),
                            ),
                            Expanded(child: Divider(color: AdminColors.border)),
                          ],
                        ),
                        SizedBox(height: 20),
                        TextField(
                          controller: nameController,
                          style: TextStyle(color: AdminColors.textPrimary),
                          decoration: InputDecoration(
                            labelText: 'Rider Name',
                            labelStyle: TextStyle(color: AdminColors.textSecondary),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        SizedBox(height: 12),
                        TextField(
                          controller: phoneController,
                          keyboardType: TextInputType.phone,
                          style: TextStyle(color: AdminColors.textPrimary),
                          decoration: InputDecoration(
                            labelText: 'Rider Phone',
                            labelStyle: TextStyle(color: AdminColors.textSecondary),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ],
                    ),
                  );
                }
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: TextStyle(color: AdminColors.textSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminColors.accent1,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                if (nameController.text.trim().isEmpty || phoneController.text.trim().isEmpty) {
                  return;
                }
                viewModel.advanceOrderStatus(
                  order.orderId!, 
                  order.status,
                  deliveryPersonName: nameController.text.trim(),
                  deliveryPersonPhone: phoneController.text.trim(),
                  deliveryPersonId: selectedRider?.id,
                );
                Navigator.pop(context);
              },
              child: Text('Assign & Send', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }
}
