import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../../ViewModels/order_viewModel.dart';
import '../../../Resources/AppColors.dart';

class OrderTrackingView extends StatefulWidget {
  final String orderId;
  const OrderTrackingView({super.key, required this.orderId});

  @override
  State<OrderTrackingView> createState() => _OrderTrackingViewState();
}

class _OrderTrackingViewState extends State<OrderTrackingView> {
  final MapController _mapController = MapController();
  bool _isFirstLoad = true;
  LatLng? _currentRiderPos;

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orderViewModel = Provider.of<OrderViewModel>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Track Rider Live"),
        backgroundColor: MyColors.primary,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<Map<String, double>?>(
        stream: orderViewModel.getRiderLocation(widget.orderId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.location_off, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  const Text(
                    "Rider hasn't started sharing location yet",
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Wait for the rider to start delivery",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          final lat = snapshot.data!['lat']!;
          final lng = snapshot.data!['lng']!;
          final riderPos = LatLng(lat, lng);
          _currentRiderPos = riderPos;

          // Update map center when location changes
          if (!_isFirstLoad) {
               _mapController.move(riderPos, _mapController.camera.zoom);
          } else {
             _isFirstLoad = false;
          }

          return FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: riderPos,
              initialZoom: 15.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.onebite.app',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: riderPos,
                    width: 100,
                    height: 100,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: MyColors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 10,
                                spreadRadius: 2,
                              )
                            ],
                          ),
                          child: const Icon(
                            Icons.sports_motorsports,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 6,
                              )
                            ],
                          ),
                          child: const Text(
                            "Rider Live",
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white,
        child: Icon(Icons.my_location, color: MyColors.primary),
        onPressed: () {
          if (_currentRiderPos != null) {
             _mapController.move(_currentRiderPos!, 15.0);
          }
        },
      ),
    );
  }
}
