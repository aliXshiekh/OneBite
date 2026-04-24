import 'package:flutter/material.dart';
import 'package:onebite/Models/PizzaModel.dart';
import 'package:onebite/Models/burgerModel.dart';
import 'package:onebite/Models/dealsModel.dart';
import 'package:onebite/Models/desertModel.dart';
import 'package:onebite/Models/DrinksModel.dart';
import 'package:onebite/Resources/AppColors.dart';
import 'package:onebite/Utils/routes/AppRoutes.dart';
import 'package:onebite/ViewModels/admin/addBurger_viewModel.dart';
import 'package:onebite/ViewModels/admin/addDeal_viewModel.dart';
import 'package:onebite/ViewModels/admin/addDesert_viewModel.dart';
import 'package:onebite/ViewModels/admin/addDrink_viewModel.dart';
import 'package:onebite/ViewModels/admin/addPizza_viewModel.dart';
import 'package:onebite/ViewModels/search_viewModel.dart';
import 'package:provider/provider.dart';

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_focusNode);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _runSearch(String value, SearchViewModel searchViewModel) async {
    if (!mounted) return;
    final dealsProvider = Provider.of<AddDealsViewModel>(context, listen: false);
    final pizzaProvider = Provider.of<AddpizzaViewmodel>(context, listen: false);
    final burgerProvider = Provider.of<AddburgerViewmodel>(context, listen: false);
    final desertProvider = Provider.of<AddDesertViewModel>(context, listen: false);
    final drinkProvider = Provider.of<AddDrinkViewModel>(context, listen: false);

    final deals = await dealsProvider.fetchdeals().first;
    final pizzas = await pizzaProvider.fetchPizzas().first;
    final burgers = await burgerProvider.fetchBurgers().first;
    final deserts = await desertProvider.getDesert().first;
    final drinks = await drinkProvider.getDrinks().first;

    searchViewModel.onQueryChanged(
      value,
      deals: deals,
      pizzas: pizzas,
      burgers: burgers,
      deserts: deserts,
      drinks: drinks,
    );
  }

  @override
  Widget build(BuildContext context) {
    final searchViewModel = Provider.of<SearchViewModel>(context);
    
    // We get streams/data from respective providers (already in memory theoretically, or we fetch them)
    // For a highly performant search, we just read the data. Since we might need the actual data to filter:
    final dealsProvider = Provider.of<AddDealsViewModel>(context, listen: false);
    final pizzaProvider = Provider.of<AddpizzaViewmodel>(context, listen: false);
    final burgerProvider = Provider.of<AddburgerViewmodel>(context, listen: false);
    final desertProvider = Provider.of<AddDesertViewModel>(context, listen: false);
    final drinkProvider = Provider.of<AddDrinkViewModel>(context, listen: false);

    return Scaffold(
      backgroundColor: MyColors.background,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(80),
        child: Container(
          padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top, left: 8, right: 16, bottom: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              IconButton(
                icon: Icon(Icons.arrow_back_ios_new, color: MyColors.text),
                onPressed: () {
                  searchViewModel.clearSearch();
                  Navigator.pop(context);
                },
              ),
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: MyColors.background,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: _searchController,
                    focusNode: _focusNode,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (value) {
                      searchViewModel.saveSearch(value);
                    },
                    onChanged: (value) {
                      _runSearch(value, searchViewModel);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search for pizza, burger, etc.',
                      hintStyle: TextStyle(color: MyColors.text.withOpacity(0.4), fontSize: 15),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.close, color: MyColors.text.withOpacity(0.6), size: 20),
                              onPressed: () {
                                _searchController.clear();
                                searchViewModel.clearSearch();
                              },
                            )
                          : Icon(Icons.search, color: MyColors.titleOrange),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: _buildBody(searchViewModel),
    );
  }

  Widget _buildBody(SearchViewModel viewModel) {
    switch (viewModel.state) {
      case SearchState.idle:
        return _buildIdleState(viewModel);
      case SearchState.loading:
        return Center(
          child: CircularProgressIndicator(color: MyColors.primary),
        );
      case SearchState.empty:
        return _buildEmptyState();
      case SearchState.results:
        return _buildResultsState(viewModel);
    }
  }

  Widget _buildIdleState(SearchViewModel viewModel) {
    if (viewModel.recentSearches.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.manage_search, size: 80, color: MyColors.text.withOpacity(0.2)),
            SizedBox(height: 16),
            Text(
              'Looking for something?',
              style: TextStyle(
                color: MyColors.text.withOpacity(0.6),
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Search for your favorite food',
              style: TextStyle(color: MyColors.text.withOpacity(0.4), fontSize: 14),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Searches',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: MyColors.text,
                ),
              ),
              TextButton(
                onPressed: () => viewModel.clearHistory(),
                child: Text(
                  'Clear All',
                  style: TextStyle(color: MyColors.primary, fontWeight: FontWeight.bold),
                ),
              )
            ],
          ),
          SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              itemCount: viewModel.recentSearches.length,
              itemBuilder: (context, index) {
                final term = viewModel.recentSearches[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.history, color: MyColors.text.withOpacity(0.4)),
                  title: Text(
                    term,
                    style: TextStyle(
                      color: MyColors.text,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  trailing: IconButton(
                    icon: Icon(Icons.close, color: MyColors.text.withOpacity(0.4), size: 20),
                    onPressed: () => viewModel.removeHistoryItem(term),
                  ),
                  onTap: () {
                    _searchController.text = term;
                    _searchController.selection = TextSelection.fromPosition(
                      TextPosition(offset: _searchController.text.length),
                    );
                    _runSearch(term, viewModel);
                  },
                );
              },
            ),
          )
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80, color: MyColors.text.withOpacity(0.2)),
          SizedBox(height: 16),
          Text(
            'No results found',
            style: TextStyle(
              color: MyColors.text,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Try searching for something else.',
            style: TextStyle(color: MyColors.text.withOpacity(0.5), fontSize: 15),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsState(SearchViewModel viewModel) {
    return ListView.builder(
      physics: BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      itemCount: viewModel.searchResults.length,
      itemBuilder: (context, index) {
        final item = viewModel.searchResults[index];
        String name = '';
        String price = '';
        String? imageUrl;
        VoidCallback onTap = () {};
        String categoryBadge = '';

        if (item is DealsModel) {
          name = item.title;
          price = item.price ?? '';
          imageUrl = item.imageUrl;
          categoryBadge = 'Deal';
          onTap = () {
            viewModel.saveSearch(viewModel.currentQuery);
            Navigator.pushNamed(context, RouteName.dealsDeatail, arguments: item);
          };
        } else if (item is PizzaModel) {
          name = item.name ?? '';
          price = item.price ?? '';
          imageUrl = item.imageUrl;
          categoryBadge = 'Pizza';
          onTap = () {
             viewModel.saveSearch(viewModel.currentQuery);
             Navigator.pushNamed(context, RouteName.pizzaDetail, arguments: item);
          };
        } else if (item is BurgerModel) {
          name = item.name ?? '';
          price = item.price ?? '';
          imageUrl = item.imageUrl;
          categoryBadge = 'Burger';
          onTap = () {
             viewModel.saveSearch(viewModel.currentQuery);
             Navigator.pushNamed(context, RouteName.burgerDetail, arguments: item);
          };
        } else if (item is DesertModel) {
          name = item.name ?? '';
          price = item.price ?? '';
          imageUrl = item.imageUrl;
          categoryBadge = 'Dessert';
          onTap = () {
             viewModel.saveSearch(viewModel.currentQuery);
             Navigator.pushNamed(context, RouteName.desertDetail, arguments: item);
          };
        } else if (item is DrinksModel) {
          name = item.name ?? '';
          price = item.price ?? '';
          imageUrl = item.image;
          categoryBadge = 'Drink';
          onTap = () {
            viewModel.saveSearch(viewModel.currentQuery);
            // Drinks might not have detail
          };
        }

        return Container(
          margin: EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: MyColors.primary.withOpacity(0.06),
                blurRadius: 10,
                offset: Offset(0, 4),
              )
            ],
            border: Border.all(color: MyColors.primary.withOpacity(0.05)),
          ),
          child: ListTile(
            contentPadding: EdgeInsets.all(12),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: imageUrl != null && imageUrl.isNotEmpty
                  ? Image.network(imageUrl, width: 60, height: 60, fit: BoxFit.cover, errorBuilder: (_,__,___) => Container(width: 60, height: 60, color: MyColors.lightYellowCategories, child: Icon(Icons.fastfood, color: MyColors.primary)))
                  : Container(
                      width: 60,
                      height: 60,
                      color: MyColors.lightYellowCategories,
                      child: Icon(Icons.fastfood, color: MyColors.primary)
                    ),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  )
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: MyColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6)
                  ),
                  child: Text(
                    categoryBadge,
                    style: TextStyle(fontSize: 10, color: MyColors.primary, fontWeight: FontWeight.bold)
                  ),
                ),
              ],
            ),
            subtitle: Text(
              '€$price',
              style: TextStyle(color: MyColors.titleOrange, fontWeight: FontWeight.w800, fontSize: 14)
            ),
            trailing: Icon(Icons.arrow_forward_ios, size: 16, color: MyColors.text.withOpacity(0.5)),
            onTap: onTap,
          ),
        );
      },
    );
  }
}
