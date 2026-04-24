import 'dart:io';

import 'package:flutter/material.dart';
import 'package:onebite/Models/DrinksModel.dart';
import 'package:onebite/ViewModels/admin/addDrink_viewModel.dart';
import 'package:provider/provider.dart';
import '../../../Services/cloudinary_service.dart';
import '../../../Services/image_picker_service.dart';
import '../admin_theme.dart';

class AddDrinkView extends StatefulWidget {
  const AddDrinkView({super.key});

  @override
  State<AddDrinkView> createState() => _AddDrinkViewState();
}

class _AddDrinkViewState extends State<AddDrinkView> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController imageController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _selectedCategory = 'Cold';

  File? _selectedImage;
  String? _uploadedImageUrl;
  bool _isUploading = false;

  Future<void> _pickAndUpload() async {
    File? image = await ImagePickerService.pickImage();
    if (image == null) {
      return;
    }
    setState(() {
      _selectedImage = image;
      _isUploading = true;
      _uploadedImageUrl = null;
    });
    String? url = await CloudinaryService.uploadImage(image);
    setState(() {
      _uploadedImageUrl = url;
      _isUploading = false;
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    imageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<AddDrinkViewModel>(context);

    return AdminFormScaffold(
      title: 'Add Drink',
      icon: Icons.local_drink,
      iconColor1: Color(0xFF29B6F6),
      iconColor2: Color(0xFF0288D1),
      formKey: _formKey,
      onSave: () async {
        if (_formKey.currentState!.validate()) {
          DrinksModel newDrink = DrinksModel(
            name: nameController.text.trim(),
            price: priceController.text.trim(),
            category: _selectedCategory,
            image:  _uploadedImageUrl ??
                'https://via.placeholder.com/400x400?text=Burger',
            available: true,
          );
          await viewModel.addDrinks(newDrink, context);
          nameController.clear();
          priceController.clear();
          imageController.clear();
          setState(() {

            _selectedImage = null;
            _uploadedImageUrl = null;
          });
        }
      },
      children: [
        buildAdminField(
          'Drink Name',
          nameController,
          'e.g., Lemon Mint',
          validator: (v) => v!.isEmpty ? 'Drink name is required' : null,
        ),
        buildAdminField(
          'Price',
          priceController,
          'e.g., 3.50',
          keyboard: TextInputType.number,
          validator: (v) {
            if (v!.isEmpty) return 'Price is required';
            if (double.tryParse(v) == null) return 'Invalid price';
            return null;
          },
        ),
        buildAdminDropdown(
          label: 'Category',
          value: _selectedCategory,
          items: ['Cold', 'Hot', 'Juice', 'Smoothie', 'Other'],
          onChanged: (v) => setState(() => _selectedCategory = v!),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Burger Image',
              style: TextStyle(
                color: AdminColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
            SizedBox(height: 8),
            GestureDetector(
              onTap: _isUploading ? null : _pickAndUpload,
              child: Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AdminColors.inputFill,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _uploadedImageUrl != null
                        ? Colors.green
                        : AdminColors.border,
                    width: _uploadedImageUrl != null ? 1.5 : 1,
                  ),
                ),
                child: _isUploading
                    ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                        color: AdminColors.accent1, strokeWidth: 2.5),
                    SizedBox(height: 12),
                    Text(
                      'Uploading...',
                      style: TextStyle(
                          color: AdminColors.textSecondary,
                          fontSize: 13),
                    ),
                  ],
                )
                    : _selectedImage != null
                    ? Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.file(
                        _selectedImage!,
                        width: double.infinity,
                        height: 150,
                        fit: BoxFit.cover,
                      ),
                    ),
                    // Retake button
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.edit,
                            color: Colors.white, size: 16),
                      ),
                    ),
                  ],
                )
                    : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AdminColors.border,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.add_photo_alternate_outlined,
                        color: AdminColors.textSecondary,
                        size: 32,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Tap to select image',
                      style: TextStyle(
                        color: AdminColors.textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'JPG, PNG supported',
                      style: TextStyle(
                        color: AdminColors.textSecondary
                            .withOpacity(0.5),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Upload status
            if (_uploadedImageUrl != null) ...[
              SizedBox(height: 8),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 16),
                    SizedBox(width: 8),
                    Text(
                      'Image uploaded successfully',
                      style: TextStyle(color: Colors.green, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],

            if (_selectedImage != null && _uploadedImageUrl == null &&
                !_isUploading) ...[
              SizedBox(height: 8),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red, size: 16),
                    SizedBox(width: 8),
                    Text(
                      'Upload failed. Tap image to retry.',
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],

            SizedBox(height: 16),
          ],
        ),
      ],
    );
  }
}