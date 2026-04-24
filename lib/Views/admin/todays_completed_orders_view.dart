import 'package:flutter/material.dart';
import 'package:onebite/Models/OrderModel.dart';
import 'package:onebite/Repositories/Order_Repo.dart';
import 'package:onebite/Resources/AppColors.dart';

class TodaysCompletedOrdersView extends StatefulWidget {
  const TodaysCompletedOrdersView({Key? key}) : super(key: key);

  @override
  State<TodaysCompletedOrdersView> createState() => _TodaysCompletedOrdersViewState();
}

class _TodaysCompletedOrdersViewState extends State<TodaysCompletedOrdersView> {
  final OrderRepo _orderRepo = OrderRepo();
  String _searchQuery = '';

  // Helper method to format time from ISO string
  String _formatTime(String? isoString) {
    if (isoString == null || isoString.isEmpty) return 'Unknown Time';
    try {
      DateTime date = DateTime.parse(isoString).toLocal();
      String hour = date.hour > 12 ? (date.hour - 12).toString() : (date.hour == 0 ? '12' : date.hour.toString());
      String min = date.minute.toString().padLeft(2, '0');
      String ampm = date.hour >= 12 ? 'PM' : 'AM';
      return '$hour:$min $ampm';
    } catch (e) {
      return 'Unknown Time';
    }
  }

  // Helper method to gather all items into a readable string
  String _formatItems(List<dynamic> items) {
    if (items.isEmpty) return 'No items';
    List<String> names = items.map((item) {
      int qty = item['quantity'] ?? 1;
      String name = item['name'] ?? item['title'] ?? 'Item';
      return '${qty}x $name';
    }).toList();
    return names.join(', ');
  }

  // Helper widget for small icon + text rows (Meta Info)
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: MyColors.primary.withOpacity(0.6)),
        const SizedBox(width: 8),
        Text(
          '$label ',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: MyColors.text.withOpacity(0.5),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: MyColors.text.withOpacity(0.8),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColors.background,
      appBar: AppBar(
        elevation: 0,
        title: const Text(
          'Today\'s Completed Orders',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: MyColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // ========== STYLISH SEARCH BAR ==========
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            decoration: BoxDecoration(
              color: MyColors.primary,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
              boxShadow: [
                BoxShadow(
                  color: MyColors.primary.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search by Order ID, Name, or Phone...',
                hintStyle: TextStyle(color: MyColors.text.withOpacity(0.4)),
                prefixIcon: Icon(Icons.search, color: MyColors.titleOrange),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: MyColors.titleOrange, width: 2),
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // ========== ORDERS STREAM WIDGET ==========
          Expanded(
            child: StreamBuilder<List<OrderModel>>(
              stream: _orderRepo.getTodaysCompletedOrders(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: MyColors.primary));
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 60, color: MyColors.titleRed),
                        const SizedBox(height: 12),
                        Text(
                          "Failed to load orders.",
                          style: TextStyle(color: MyColors.text.withOpacity(0.6), fontSize: 16),
                        ),
                      ],
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.done_all, size: 80, color: Colors.green.withOpacity(0.2)),
                        const SizedBox(height: 16),
                        const Text(
                          "No completed orders yet today.",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "They will appear here once delivered.",
                          style: TextStyle(color: MyColors.text.withOpacity(0.5)),
                        ),
                      ],
                    ),
                  );
                }

                // Apply the local search filter
                final allCompletedToday = snapshot.data!;
                final filteredOrders = allCompletedToday.where((order) {
                  if (_searchQuery.isEmpty) return true;

                  final nameMatch = (order.userName ?? '').toLowerCase().contains(_searchQuery);
                  final idMatch = (order.orderId ?? '').toLowerCase().contains(_searchQuery);
                  final phoneMatch = (order.userPhone ?? '').toLowerCase().contains(_searchQuery);

                  return nameMatch || idMatch || phoneMatch;
                }).toList();

                if (filteredOrders.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 80, color: MyColors.text.withOpacity(0.2)),
                        const SizedBox(height: 16),
                        const Text(
                          "No orders matched your search.",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(left: 16, right: 16, top: 10, bottom: 30),
                  physics: const BouncingScrollPhysics(),
                  itemCount: filteredOrders.length,
                  itemBuilder: (context, index) {
                    final order = filteredOrders[index];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: MyColors.primary.withOpacity(0.08),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                        border: Border.all(color: MyColors.primary.withOpacity(0.05)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top Row: Customer Name & Completed Badge
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: MyColors.lightYellowCategories,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(Icons.person, color: MyColors.primary, size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    order.userName ?? 'Unknown Customer',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                      color: MyColors.text,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                                ),
                                child: const Text(
                                  'Completed',
                                  style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                          
                          const SizedBox(height: 12),
                          Divider(color: Colors.grey.shade200, thickness: 1.5),
                          const SizedBox(height: 12),

                          // Meta Info columns limit
                          _buildInfoRow(Icons.tag, 'Order ID:', order.orderId ?? 'N/A'),
                          const SizedBox(height: 8),
                          _buildInfoRow(Icons.access_time_filled, 'Time Delivered:', _formatTime(order.createdAt)),
                          const SizedBox(height: 8),
                          _buildInfoRow(Icons.phone, 'Phone:', order.userPhone ?? 'N/A'),
                          
                          if (order.userAddress != null && order.userAddress!.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            _buildInfoRow(Icons.location_on, 'Address:', order.userAddress!),
                          ],

                          const SizedBox(height: 16),
                          
                          // Items summary box
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: MyColors.background, // A light contrasting background
                              borderRadius: BorderRadius.circular(12),
                            ),
                            width: double.infinity,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'ITEMS (${order.items.length})',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11,
                                    color: MyColors.text.withOpacity(0.5),
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _formatItems(order.items),
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: MyColors.text.withOpacity(0.8),
                                    height: 1.4,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          if (order.deliveryPersonName != null && order.deliveryPersonName!.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            _buildInfoRow(Icons.delivery_dining, 'Delivered By:', order.deliveryPersonName!),
                          ],

                          const SizedBox(height: 16),
                          
                          // Grand Total & Payment Method Row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.payment, size: 18, color: MyColors.titleOrange),
                                  const SizedBox(width: 6),
                                  Text(
                                    order.paymentMethod ?? 'Cash on Delivery',
                                    style: TextStyle(
                                      color: MyColors.titleOrange,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'Grand Total',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: MyColors.text.withOpacity(0.5)
                                    )
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '€${order.grandTotal.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                      color: MyColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
