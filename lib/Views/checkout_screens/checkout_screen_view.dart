import 'package:flutter/material.dart';
import 'package:onebite/Models/addtoCartModel.dart';
import 'package:onebite/Resources/AppColors.dart';
import 'package:onebite/Utils/routes/AppRoutes.dart';
import 'package:onebite/Utils/utils.dart';
import 'package:onebite/ViewModels/CartItem_viewModel.dart';
import 'package:onebite/ViewModels/order_viewModel.dart';
import 'package:provider/provider.dart';

class CheckoutView extends StatefulWidget {
  final double total;
  final List<CartItemModel> cartItems;

  const CheckoutView({
    super.key,
    required this.total,
    required this.cartItems,
  });

  @override
  State<CheckoutView> createState() => _CheckoutViewState();
}


class _CheckoutViewState extends State<CheckoutView> {
  final _formKey = GlobalKey<FormState>();
  //  initialize inline, no late, no initState needed
  double get subtotal => widget.total / 1.1;
  double get tax => widget.total - subtotal;
  double get deliveryFee => 2.50;
  double get grandTotal => widget.total + deliveryFee;

  // Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController90 = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  // Payment method
  String selectedPayment = 'Cash on Delivery';

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController90.dispose();
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColors.background,
      appBar: AppBar(
        backgroundColor: MyColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: MyColors.text),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Checkout',
          style: TextStyle(
            color: MyColors.titleOrange,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Order Summary Section
                _buildSectionTitle('Order Summary'),
                SizedBox(height: 12),
                _buildOrderSummaryCard(),
                SizedBox(height: 24),

                // Delivery Information Section
                _buildSectionTitle('Delivery Information'),
                SizedBox(height: 12),
                _buildDeliveryForm(),
                SizedBox(height: 24),

                // Payment Method Section
                _buildSectionTitle('Payment Method'),
                SizedBox(height: 12),
                _buildPaymentMethod(),
                SizedBox(height: 24),

                // Order Notes (Optional)
                _buildSectionTitle('Order Notes (Optional)'),
                SizedBox(height: 12),
                _buildNotesField(),
                SizedBox(height: 32),

                // Price Breakdown
                _buildPriceBreakdown(),
                SizedBox(height: 24),

                // Place Order Button
                _buildPlaceOrderButton(),
                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Section Title
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: MyColors.text,
      ),
    );
  }

  // Order Summary Card
  Widget _buildOrderSummaryCard() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: MyColors.titleOrange.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${widget.cartItems.length} Items',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Edit Cart',
                  style: TextStyle(color: MyColors.titleOrange),
                ),
              ),
            ],
          ),
          Divider(),
          SizedBox(height: 8),

          // List of items
          ...widget.cartItems.map((item) => Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '${item.quantity}x ${item.itemName}',
                    style: TextStyle(fontSize: 14),
                  ),
                ),
                Text(
                  '€${item.totalPrice?.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  // Delivery Form
  Widget _buildDeliveryForm() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: MyColors.titleOrange.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Name
          TextFormField(
            controller: nameController,
            decoration: _inputDecoration('Full Name', Icons.person),
            validator: (value) =>
            value!.isEmpty ? 'Name is required' : null,
          ),
          SizedBox(height: 16),

          // Phone
          TextFormField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            decoration: _inputDecoration('Phone Number', Icons.phone),
            validator: (value) =>
            value!.isEmpty ? 'Phone is required' : null,
          ),
          SizedBox(height: 16),

          // Address
          TextFormField(
            controller: addressController90,
            maxLines: 3,
            decoration: _inputDecoration('Delivery Address', Icons.location_on),
            validator: (value) =>
            value!.isEmpty ? 'Address is required' : null,
          ),
        ],
      ),
    );
  }

  // Payment Method
  Widget _buildPaymentMethod() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: MyColors.titleOrange.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          _buildPaymentOption(
            'Cash on Delivery',
            Icons.payments_outlined,
            'Pay when you receive',
          ),
          SizedBox(height: 12),
          _buildPaymentOption(
            'Card Payment',
            Icons.credit_card,
            'Pay with debit/credit card',
          ),
        ],
      ),
    );
  }

  // Payment Option
  Widget _buildPaymentOption(String title, IconData icon, String subtitle) {
    bool isSelected = selectedPayment == title;
    return InkWell(
      onTap: () {
        setState(() {
          selectedPayment = title;
        });
      },
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? MyColors.lightYellowCategories
              : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? MyColors.titleOrange
                : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? MyColors.titleOrange : MyColors.text,
              size: 28,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? MyColors.titleOrange : MyColors.text,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: MyColors.text.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: MyColors.titleOrange,
              ),
          ],
        ),
      ),
    );
  }

  // Notes Field
  Widget _buildNotesField() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: MyColors.titleOrange.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: TextFormField(
        controller: notesController,
        maxLines: 3,
        decoration: InputDecoration(
          hintText: 'Any special instructions? (e.g., extra spicy, no onions)',
          border: InputBorder.none,
          hintStyle: TextStyle(
            color: MyColors.text.withOpacity(0.4),
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  // Price Breakdown
  Widget _buildPriceBreakdown() {
    // ✅ Remove the local declarations — use state variables directly
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MyColors.lightYellowCategories,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _buildPriceRow('Subtotal', subtotal),
          SizedBox(height: 8),
          _buildPriceRow('Tax (10%)', tax),
          SizedBox(height: 8),
          _buildPriceRow('Delivery Fee', deliveryFee),
          SizedBox(height: 12),
          Divider(thickness: 1.5),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: MyColors.text,
                ),
              ),
              Text(
                '€${grandTotal.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: MyColors.titleOrange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Price Row
  Widget _buildPriceRow(String label, double amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 16),
        ),
        Text(
          '€${amount.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // Place Order Button
  Widget _buildPlaceOrderButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            _placeOrder();
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: MyColors.titleRed,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          'Place Order',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // Place Order Logic
  void _placeOrder() async {
    final orderViewModel=Provider.of<OrderViewModel>(context,listen: false);
    final success=await orderViewModel.placeOrder(
      cartItems: widget.cartItems, 
      subTotal:subtotal+tax, 
      deliveryFee:deliveryFee, 
      grandTotal: grandTotal, 
      deliveryName: nameController.text.trim(), 
      deliveryPhone: phoneController.text.trim(), 
      deliveryAddress: addressController90.text.trim(),
      paymentMethod: selectedPayment,
      orderNotes: notesController.text.trim(),
    );
    if(success){
      final cartViewModel = Provider.of<CartViewModel>(context, listen: false);
      await cartViewModel.clearCart();
      _showSuccessDialog();
    }
    else{
      Utils.flushToastError(context, 'failed to place order please try again');
    }
  }

  // Success Dialog
  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle,
              color: MyColors.success,
              size: 80,
            ),
            SizedBox(height: 20),
            Text(
              'Order Placed!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'Your order has been placed successfully.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: MyColors.text.withOpacity(0.7),
              ),
            ),
            SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(context, RouteName.home, (route) => false);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: MyColors.titleOrange,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Back to Home',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Input Decoration
  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: MyColors.titleOrange),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: MyColors.titleOrange, width: 2),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    );
  }
}