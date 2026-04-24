import 'dart:io';
import 'package:flutter/material.dart';
import 'package:onebite/Models/PizzaModel.dart';
import 'package:onebite/Models/burgerModel.dart';
import 'package:onebite/Models/desertModel.dart';
import 'package:onebite/Models/DrinksModel.dart';
import 'package:onebite/Models/dealsModel.dart';
import 'package:onebite/ViewModels/admin/menuManagement_viewModel.dart';
import 'package:onebite/Views/admin/admin_theme.dart';
import 'package:provider/provider.dart';
import '../../../Services/cloudinary_service.dart';
import '../../../Services/image_picker_service.dart';

class UpdateItemView extends StatefulWidget {
  final dynamic item;
  final String type;

  const UpdateItemView({super.key, required this.item, required this.type});

  @override
  State<UpdateItemView> createState() => _UpdateItemViewState();
}

class _UpdateItemViewState extends State<UpdateItemView> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController prepTimeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  File? _selectedImage;
  String? _uploadedImageUrl;
  bool _isUploading = false;
  String _selectedCategory = 'Vegetarian';

  @override
  void initState() {
    super.initState();
    _prefillData();
  }

  void _prefillData() {
    final item = widget.item;
    if (widget.type == 'pizza') {
      nameController.text = item.name ?? "";
      descriptionController.text = item.description ?? "";
      priceController.text = item.price ?? "";
      prepTimeController.text = item.prepTime ?? "";
      _uploadedImageUrl = item.imageUrl;
      _selectedCategory = item.category ?? "Vegetarian";
    } else if (widget.type == 'burger') {
      nameController.text = item.name ?? "";
      descriptionController.text = item.description ?? "";
      priceController.text = item.price ?? "";
      prepTimeController.text = item.prepTime ?? "";
      _uploadedImageUrl = item.imageUrl;
      _selectedCategory = item.category ?? "Vegetarian";
    } else if (widget.type == 'drink') {
      nameController.text = item.name ?? "";
      priceController.text = item.price ?? "";
      _uploadedImageUrl = item.image;
      _selectedCategory = item.category ?? "Cold";
    } else if (widget.type == 'desert') {
      nameController.text = item.name ?? "";
      descriptionController.text = item.description ?? "";
      priceController.text = item.price ?? "";
      prepTimeController.text = item.prepTime ?? "";
      _uploadedImageUrl = item.imageUrl;
    } else if (widget.type == 'deal') {
      nameController.text = item.title ?? "";
      descriptionController.text = item.description ?? "";
      priceController.text = item.price ?? "";
      _uploadedImageUrl = item.imageUrl;
    }
  }

  Future<void> _pickAndUpload() async {
    File? image = await ImagePickerService.pickImage();
    if (image == null) return;
    setState(() {
      _selectedImage = image;
      _isUploading = true;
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
    descriptionController.dispose();
    priceController.dispose();
    prepTimeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<MenuManagementViewModel>(context, listen: false);

    return AdminFormScaffold(
      title: 'Update ${widget.type}',
      icon: Icons.edit,
      iconColor1: Colors.blue,
      iconColor2: Colors.lightBlueAccent,
      formKey: _formKey,
      onSave: () async {
        if (_formKey.currentState!.validate()) {
          bool success = false;
          if (widget.type == 'pizza') {
            final updated = PizzaModel(
              id: widget.item.id,
              name: nameController.text.trim(),
              description: descriptionController.text.trim(),
              price: priceController.text.trim(),
              prepTime: prepTimeController.text.trim(),
              category: _selectedCategory,
              imageUrl: _uploadedImageUrl,
              isAvailable: widget.item.isAvailable,
              createdAt: widget.item.createdAt,
            );
            success = await viewModel.updatePizza(updated);
          } else if (widget.type == 'burger') {
            final updated = BurgerModel(
              id: widget.item.id,
              name: nameController.text.trim(),
              description: descriptionController.text.trim(),
              price: priceController.text.trim(),
              prepTime: prepTimeController.text.trim(),
              category: _selectedCategory,
              imageUrl: _uploadedImageUrl,
              isAvailable: widget.item.isAvailable,
              createdAt: widget.item.createdAt,
            );
            success = await viewModel.updateBurger(updated);
          } else if (widget.type == 'drink') {
            final updated = DrinksModel(
              id: widget.item.id,
              name: nameController.text.trim(),
              price: priceController.text.trim(),
              image: _uploadedImageUrl,
              category: _selectedCategory,
              available: widget.item.available,
            );
            success = await viewModel.updateDrink(updated);
          } else if (widget.type == 'desert') {
             final updated = DesertModel(
              id: widget.item.id,
              name: nameController.text.trim(),
              description: descriptionController.text.trim(),
              price: priceController.text.trim(),
              prepTime: prepTimeController.text.trim(),
              category: widget.item.category,
              servingSize: widget.item.servingSize,
              calories: widget.item.calories,
              imageUrl: _uploadedImageUrl,
              isAvailable: widget.item.isAvailable,
              createdAt: widget.item.createdAt,
            );
            success = await viewModel.updateDesert(updated);
          } else if (widget.type == 'deal') {
            final updated = DealsModel(
              id: widget.item.id,
              title: nameController.text.trim(),
              subtitle: widget.item.subtitle,
              description: descriptionController.text.trim(),
              price: priceController.text.trim(),
              imageUrl: _uploadedImageUrl,
              discount: widget.item.discount,
              createdAt: widget.item.createdAt,
              isActive: widget.item.isActive,
            );
            success = await viewModel.updateDeal(updated);
          }

          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Item updated successfully')));
            Navigator.pop(context);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to update item')));
          }
        }
      },
      children: [
        buildAdminField('Name', nameController, 'Enter name', validator: (v) => v!.isEmpty ? 'Required' : null),
        if (widget.type != 'drink')
          buildAdminField('Description', descriptionController, 'Enter description', maxLines: 3),
        buildAdminField('Price', priceController, 'Enter price', keyboard: TextInputType.number),
        if (widget.type == 'pizza' || widget.type == 'burger' || widget.type == 'desert')
          buildAdminField('Prep Time', prepTimeController, 'e.g., 20 min'),

        // Image picker
        Text('Image', style: TextStyle(color: AdminColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
        SizedBox(height: 8),
        GestureDetector(
          onTap: _isUploading ? null : _pickAndUpload,
          child: Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AdminColors.inputFill,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AdminColors.border),
            ),
            child: _isUploading
                ? Center(child: CircularProgressIndicator(color: AdminColors.accent1))
                : _uploadedImageUrl != null
                ? ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.network(_uploadedImageUrl!, fit: BoxFit.cover),
                )
                : Center(child: Icon(Icons.add_a_photo, size: 40, color: AdminColors.textSecondary)),
          ),
        ),
        SizedBox(height: 20),
      ],
    );
  }
}
