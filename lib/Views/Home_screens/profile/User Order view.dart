import 'package:flutter/material.dart';
import 'package:onebite/Models/OrderModel.dart';
import 'package:onebite/Resources/AppColors.dart';
import 'package:onebite/ViewModels/order_viewModel.dart';
import 'package:onebite/Utils/routes/AppRoutes.dart';
import 'package:provider/provider.dart';

class UserOrdersView extends StatelessWidget {
  const UserOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    final orderViewModel = Provider.of<OrderViewModel>(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Color(0xFFFFF9E6),
        appBar: AppBar(
          backgroundColor: Color(0xFFFFF9E6),
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: MyColors.text),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'My Orders',
            style: TextStyle(
              color: MyColors.text,
              fontWeight: FontWeight.w900,
              fontSize: 22,
            ),
          ),
          bottom: TabBar(
            labelColor: MyColors.primary,
            unselectedLabelColor: MyColors.text.withOpacity(0.5),
            indicatorColor: MyColors.primary,
            tabs: [
              Tab(text: 'Active Orders'),
              Tab(text: 'Completed'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildOrdersList(context, orderViewModel.getUserActiveOrders()),
            _buildOrdersList(context, orderViewModel.getUserCompletedOrders()),
          ],
        ),
      ),
    );
  }

  Widget _buildOrdersList(BuildContext context, Stream<List<OrderModel>> stream) {
    return StreamBuilder<List<OrderModel>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(color: MyColors.primary),
          );
        }

        if (snapshot.hasError) {
          print('❌ Orders error: ${snapshot.error}');
          return _buildErrorState();
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return _buildEmptyState(context);
        }

        final orders = snapshot.data!;

        return ListView.builder(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 30),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            return _buildOrderCard(context, orders[index]);
          },
        );
      },
    );
  }

  // ── Order card ─────────────────────────────────────────────────────────────

  Widget _buildOrderCard(BuildContext context, OrderModel order) {
    final statusData = _getStatusData(order.status);

    return GestureDetector(
      onTap: () => _showOrderDetail(context, order),
      child: Container(
        margin: EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──────────────────────────────────────────────────
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    MyColors.primary.withOpacity(0.08),
                    MyColors.titleRed.withOpacity(0.04),
                  ],
                ),
                borderRadius:
                BorderRadius.vertical(top: Radius.circular(18)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order #${_shortId(order.orderId)}',
                          style: TextStyle(
                            color: MyColors.text,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(Icons.access_time_outlined,
                                size: 12,
                                color: MyColors.text.withOpacity(0.4)),
                            SizedBox(width: 4),
                            Text(
                              _formatDate(order.createdAt),
                              style: TextStyle(
                                color: MyColors.text.withOpacity(0.45),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Status badge
                  Container(
                    padding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusData['color'].withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: statusData['color'].withOpacity(0.3),
                          width: 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: statusData['color'],
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 6),
                        Text(
                          statusData['label'],
                          style: TextStyle(
                            color: statusData['color'],
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Items preview ────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  // Item images stacked
                  SizedBox(
                    width: _itemPreviewWidth(order.items.length),
                    height: 44,
                    child: Stack(
                      children: List.generate(
                        order.items.length > 3 ? 3 : order.items.length,
                            (i) => Positioned(
                          left: i * 28.0,
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: MyColors.lightYellowCategories,
                              border: Border.all(
                                  color: Colors.white, width: 2),
                            ),
                            child: ClipOval(
                              child: order.items[i]['itemImage'] != null &&
                                  order.items[i]['itemImage']
                                      .toString()
                                      .isNotEmpty
                                  ? Image.network(
                                order.items[i]['itemImage'],
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Icon(
                                    Icons.fastfood,
                                    color: MyColors.primary,
                                    size: 20),
                              )
                                  : Icon(Icons.fastfood,
                                  color: MyColors.primary, size: 20),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(width: 12),

                  // Item names
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.items
                              .take(2)
                              .map((i) => i['itemName'] ?? '')
                              .join(', '),
                          style: TextStyle(
                            color: MyColors.text,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 2),
                        Text(
                          '${order.items.length} item${order.items.length > 1 ? 's' : ''}',
                          style: TextStyle(
                            color: MyColors.text.withOpacity(0.45),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Footer ──────────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Row(
                children: [
                  Icon(Icons.location_on_outlined,
                      size: 14,
                      color: MyColors.text.withOpacity(0.35)),
                  SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      order.deliveryInfo?['address'] ??
                          order.userAddress ??
                          'No address',
                      style: TextStyle(
                        color: MyColors.text.withOpacity(0.4),
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(width: 8),
                  Container(
                    padding:
                    EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [MyColors.primary, MyColors.titleRed],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '€${order.grandTotal.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Tap hint
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Color(0xFFFFF9E6),
                borderRadius:
                BorderRadius.vertical(bottom: Radius.circular(18)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Tap to view details',
                    style: TextStyle(
                      color: MyColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.keyboard_arrow_down,
                      size: 16, color: MyColors.primary),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Order detail bottom sheet ──────────────────────────────────────────────

  void _showOrderDetail(BuildContext context, OrderModel order) {
    final statusData = _getStatusData(order.status);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        minChildSize: 0.4,
        builder: (_, scrollController) => Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: EdgeInsets.only(top: 10),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Sheet header
              Padding(
                padding: EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Order Details',
                            style: TextStyle(
                              color: MyColors.text,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            '#${_shortId(order.orderId)}  •  ${_formatDate(order.createdAt)}',
                            style: TextStyle(
                              color: MyColors.text.withOpacity(0.4),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: statusData['color'].withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        statusData['label'],
                        style: TextStyle(
                          color: statusData['color'],
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Divider(height: 20, indent: 20, endIndent: 20),

              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Status stepper ──────────────────────────────
                      _buildSectionLabel('Order Status'),
                      SizedBox(height: 12),
                      _buildStatusStepper(order.status),

                      SizedBox(height: 20),

                      // ── Items ───────────────────────────────────────
                      _buildSectionLabel('Items Ordered'),
                      SizedBox(height: 12),
                      ...order.items.map((item) =>
                          _buildItemRow(item)),

                      SizedBox(height: 20),

                      // ── Delivery info ───────────────────────────────
                      _buildSectionLabel('Delivery Info'),
                      SizedBox(height: 12),
                      Container(
                        padding: EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Color(0xFFFFF9E6),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          children: [
                            _detailRow(
                                Icons.person_outline,
                                order.deliveryInfo?['name'] ??
                                    order.userName ??
                                    ''),
                            SizedBox(height: 8),
                            _detailRow(
                                Icons.phone_outlined,
                                order.deliveryInfo?['phone'] ??
                                    order.userPhone ??
                                    ''),
                            SizedBox(height: 8),
                            _detailRow(
                                Icons.location_on_outlined,
                                order.deliveryInfo?['address'] ??
                                    order.userAddress ??
                                    ''),
                          ],
                        ),
                      ),

                      SizedBox(height: 20),

                      // ── Delivery Person (If any) ────────────────────────
                      if (order.deliveryPersonName != null && order.deliveryPersonName!.isNotEmpty) ...[
                        _buildSectionLabel('Delivery Rider'),
                        SizedBox(height: 12),
                        Container(
                          padding: EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: MyColors.primary.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: MyColors.primary.withOpacity(0.3)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.sports_motorsports, color: MyColors.primary, size: 24),
                              ),
                              SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      order.deliveryPersonName!,
                                      style: TextStyle(color: MyColors.text, fontSize: 15, fontWeight: FontWeight.w800),
                                    ),
                                    SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Icon(Icons.phone, size: 14, color: MyColors.text.withOpacity(0.6)),
                                        SizedBox(width: 4),
                                        Text(
                                          order.deliveryPersonPhone ?? 'No Phone',
                                          style: TextStyle(color: MyColors.text.withOpacity(0.6), fontSize: 13, fontWeight: FontWeight.w500),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              if (order.deliveryPersonId != null)
                                IconButton(
                                  onPressed: () {
                                    Navigator.pushNamed(context, 'chatScreen', arguments: {
                                      'otherUserId': order.deliveryPersonId,
                                      'otherUserName': order.deliveryPersonName ?? 'Rider',
                                    });
                                  },
                                  icon: Container(
                                    padding: EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: MyColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(Icons.chat, color: Colors.white, size: 20),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (order.status == 'OutForDelivery') ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: MyColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: () {
                                Navigator.pushNamed(context, RouteName.orderTracking, arguments: order.orderId);
                              },
                              icon: const Icon(Icons.map),
                              label: const Text("Track Rider Live", style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                        SizedBox(height: 20),
                      ],

                      // ── Bill ────────────────────────────────────────
                      _buildSectionLabel('Bill Summary'),
                      SizedBox(height: 12),
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Color(0xFFFFF9E6),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          children: [
                            _billRow('Subtotal',
                                '€${order.subtotal.toStringAsFixed(2)}'),
                            SizedBox(height: 8),
                            _billRow('Delivery Fee',
                                '€${order.deliveryFee.toStringAsFixed(2)}'),
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              child: Divider(height: 1),
                            ),
                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total Paid',
                                  style: TextStyle(
                                    color: MyColors.text,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                Text(
                                  '€${order.grandTotal.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    color: MyColors.titleRed,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Status stepper ─────────────────────────────────────────────────────────

  Widget _buildStatusStepper(String status) {
    final steps = [
      {'key': 'OrderPlaced', 'label': 'Order\nPlaced', 'icon': Icons.receipt_outlined},
      {'key': 'BeingPrepared', 'label': 'Being\nPrepared', 'icon': Icons.restaurant},
      {'key': 'OutForDelivery', 'label': 'Out for\nDelivery', 'icon': Icons.delivery_dining},
      {'key': 'OrderDelivered', 'label': 'Order\nDelivered', 'icon': Icons.check_circle_outline},
    ];

    if (status == 'cancelled') {
      return Container(
        padding: EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: MyColors.error.withOpacity(0.07),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: MyColors.error.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(Icons.cancel_outlined, color: MyColors.error),
            SizedBox(width: 10),
            Text(
              'Order has been cancelled',
              style: TextStyle(
                  color: MyColors.error, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      );
    }

    final stepKeys = steps.map((s) => s['key'] as String).toList();
    int currentIndex = stepKeys.indexOf(status);

    return Row(
      children: List.generate(steps.length, (i) {
        bool done = i <= currentIndex;
        bool isLast = i == steps.length - 1;

        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: done ? MyColors.primary : Colors.grey.shade100,
                        border: Border.all(
                          color: done
                              ? MyColors.primary
                              : Colors.grey.shade300,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        steps[i]['icon'] as IconData,
                        color: done ? Colors.white : Colors.grey.shade400,
                        size: 20,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      steps[i]['label'] as String,
                      style: TextStyle(
                        color: done
                            ? MyColors.primary
                            : MyColors.text.withOpacity(0.3),
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    height: 2,
                    margin: EdgeInsets.only(bottom: 24),
                    decoration: BoxDecoration(
                      gradient: i < currentIndex
                          ? LinearGradient(colors: [
                        MyColors.primary,
                        MyColors.primary
                      ])
                          : null,
                      color: i < currentIndex
                          ? null
                          : Colors.grey.shade200,
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  // ── Item row ───────────────────────────────────────────────────────────────

  Widget _buildItemRow(Map<String, dynamic> item) {
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Color(0xFFFFF9E6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 52,
              height: 52,
              color: Colors.white,
              child: item['itemImage'] != null &&
                  item['itemImage'].toString().isNotEmpty
                  ? Image.network(
                item['itemImage'],
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Icon(Icons.fastfood,
                    color: MyColors.primary, size: 24),
              )
                  : Icon(Icons.fastfood,
                  color: MyColors.primary, size: 24),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['itemName'] ?? '',
                  style: TextStyle(
                    color: MyColors.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 3),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: MyColors.lightYellowCategories,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'x${item['quantity']}',
                        style: TextStyle(
                          color: MyColors.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(width: 6),
                    Text(
                      '€${item['itemPrice'] ?? '0.00'} each',
                      style: TextStyle(
                        color: MyColors.text.withOpacity(0.45),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Text(
            '€${(item['totalPrice'] ?? 0.0).toStringAsFixed(2)}',
            style: TextStyle(
              color: MyColors.titleRed,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  // ── Small helpers ──────────────────────────────────────────────────────────

  Widget _buildSectionLabel(String label) {
    return Text(
      label.toUpperCase(),
      style: TextStyle(
        color: MyColors.text.withOpacity(0.4),
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.3,
      ),
    );
  }

  Widget _detailRow(IconData icon, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: MyColors.primary),
        SizedBox(width: 10),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: MyColors.text,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _billRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                color: MyColors.text.withOpacity(0.55), fontSize: 14)),
        Text(value,
            style: TextStyle(
                color: MyColors.text,
                fontSize: 14,
                fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: MyColors.lightYellowCategories,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.shopping_bag_outlined,
                size: 60, color: MyColors.primary),
          ),
          SizedBox(height: 20),
          Text(
            'No Orders Yet',
            style: TextStyle(
              color: MyColors.text,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Your order history will appear here',
            style: TextStyle(
              color: MyColors.text.withOpacity(0.45),
              fontSize: 14,
            ),
          ),
          SizedBox(height: 28),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [MyColors.primary, MyColors.titleRed],
                ),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: MyColors.primary.withOpacity(0.3),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                'Order Now',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 56, color: MyColors.error),
          SizedBox(height: 16),
          Text(
            'Error loading orders',
            style: TextStyle(
                color: MyColors.error,
                fontWeight: FontWeight.w600,
                fontSize: 16),
          ),
          SizedBox(height: 8),
          Text(
            'Please check your connection and try again',
            style: TextStyle(
                color: MyColors.text.withOpacity(0.45), fontSize: 13),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _getStatusData(String status) {
    switch (status) {
      case 'OrderPlaced':
        return {'label': 'Waiting', 'color': Color(0xFFFFB300)};
      case 'BeingPrepared':
        return {'label': 'Cooking', 'color': Color(0xFF2196F3)};
      case 'OutForDelivery':
        return {'label': 'In Transit', 'color': Color(0xFF9C27B0)};
      case 'OrderDelivered':
        return {'label': 'Completed', 'color': Color(0xFF4CAF50)};
      case 'cancelled':
        return {'label': 'Cancelled', 'color': MyColors.error};
      default:
        return {'label': 'Waiting', 'color': Color(0xFFFFB300)};
    }
  }

  double _itemPreviewWidth(int count) {
    int show = count > 3 ? 3 : count;
    return 44 + (show - 1) * 28.0;
  }

  String _shortId(String? id) =>
      id != null && id.length >= 8
          ? id.substring(0, 8).toUpperCase()
          : (id ?? '--------').toUpperCase();

  String _formatDate(String? isoDate) {
    if (isoDate == null) return '';
    try {
      final d = DateTime.parse(isoDate);
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${d.day} ${months[d.month - 1]} ${d.year}';
    } catch (_) {
      return '';
    }
  }
}