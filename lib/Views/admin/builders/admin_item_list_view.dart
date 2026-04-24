import 'package:flutter/material.dart';
import 'package:onebite/Utils/routes/AppRoutes.dart';
import 'package:onebite/ViewModels/admin/menuManagement_viewModel.dart';
import 'package:onebite/Views/admin/admin_theme.dart';
import 'package:provider/provider.dart';

class AdminItemListView extends StatelessWidget {
  final String category;
  final String mode; // 'update' or 'delete'

  const AdminItemListView({super.key, required this.category, required this.mode});

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<MenuManagementViewModel>(context, listen: false);

    return Scaffold(
      backgroundColor: AdminColors.bg,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: EdgeInsets.fromLTRB(24, 20, 24, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AdminColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AdminColors.border),
                          ),
                          child: Icon(Icons.arrow_back, color: AdminColors.textPrimary, size: 20),
                        ),
                      ),
                      SizedBox(width: 16),
                      Text(
                        '${category.toUpperCase()} Items',
                        style: TextStyle(
                          color: AdminColors.textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24),
                
                Expanded(
                  child: _buildItemList(context, viewModel),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemList(BuildContext context, MenuManagementViewModel viewModel) {
    switch (category.toLowerCase()) {
      case 'pizza':
        return StreamBuilder(
          stream: viewModel.pizzas,
          builder: (context, snapshot) => _handleSnapshot(context, snapshot, 'pizza', viewModel),
        );
      case 'burger':
        return StreamBuilder(
          stream: viewModel.burgers,
          builder: (context, snapshot) => _handleSnapshot(context, snapshot, 'burger', viewModel),
        );
      case 'drink':
        return StreamBuilder(
          stream: viewModel.drinks,
          builder: (context, snapshot) => _handleSnapshot(context, snapshot, 'drink', viewModel),
        );
      case 'desert':
        return StreamBuilder(
          stream: viewModel.deserts,
          builder: (context, snapshot) => _handleSnapshot(context, snapshot, 'desert', viewModel),
        );
      case 'deal':
        return StreamBuilder(
          stream: viewModel.deals,
          builder: (context, snapshot) => _handleSnapshot(context, snapshot, 'deal', viewModel),
        );
      default:
        return Center(child: Text('Unknown category'));
    }
  }

  Widget _handleSnapshot(BuildContext context, AsyncSnapshot snapshot, String type, MenuManagementViewModel viewModel) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return Center(child: CircularProgressIndicator(color: AdminColors.accent1));
    }
    if (snapshot.hasError) {
      return Center(child: Text('Error loading items'));
    }
    final items = snapshot.data ?? [];
    if (items.isEmpty) {
      return Center(child: Text('No items found'));
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 24),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        String name = "";
        String price = "";
        String imageUrl = "";
        String id = "";

        // Normalize item fields based on type
        if (type == 'pizza') {
          name = item.name ?? "Pizza";
          price = "${item.price}";
          imageUrl = item.imageUrl ?? "";
          id = item.id ?? "";
        } else if (type == 'burger') {
          name = item.name ?? "Burger";
          price = "${item.price}";
          imageUrl = item.imageUrl ?? "";
          id = item.id ?? "";
        } else if (type == 'drink') {
          name = item.name ?? "Drink";
          price = "${item.price}";
          imageUrl = item.image ?? "";
          id = item.id ?? "";
        } else if (type == 'desert') {
          name = item.name ?? "Dessert";
          price = "${item.price}";
          imageUrl = item.imageUrl ?? "";
          id = item.id ?? "";
        } else if (type == 'deal') {
          name = item.title ?? "Deal";
          price = "${item.price}";
          imageUrl = item.imageUrl ?? "";
          id = item.id ?? "";
        }

        return Container(
          margin: EdgeInsets.only(bottom: 16),
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AdminColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AdminColors.border),
            boxShadow: [
              BoxShadow(
                color: AdminColors.accent1.withOpacity(0.04),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Image
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  imageUrl,
                  width: 70,
                  height: 70,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 70,
                    height: 70,
                    color: AdminColors.border,
                    child: Icon(Icons.image_not_supported, color: AdminColors.textSecondary),
                  ),
                ),
              ),
              SizedBox(width: 16),
              // Name and Price
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        color: AdminColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Rs. $price',
                      style: TextStyle(
                        color: AdminColors.accent1,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              // Actions
              if (mode == 'update')
                IconButton(
                  icon: Icon(Icons.edit_note, color: Colors.blue),
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      RouteName.adminUpdateItem,
                      arguments: {'item': item, 'type': type},
                    );
                  },
                ),
              if (mode == 'delete')
                IconButton(
                  icon: Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _confirmDelete(context, viewModel, type, id, name),
                ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, MenuManagementViewModel viewModel, String type, String id, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Item'),
        content: Text('Are you sure you want to delete "$name"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              bool success = false;
              if (type == 'pizza') success = await viewModel.deletePizza(id);
              else if (type == 'burger') success = await viewModel.deleteBurger(id);
              else if (type == 'drink') success = await viewModel.deleteDrink(id);
              else if (type == 'desert') success = await viewModel.deleteDesert(id);
              else if (type == 'deal') success = await viewModel.deleteDeal(id);

              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Item deleted successfully')));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to delete item')));
              }
            },
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
