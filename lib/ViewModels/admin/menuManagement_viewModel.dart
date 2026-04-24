import 'package:flutter/material.dart';
import 'package:onebite/Models/PizzaModel.dart';
import 'package:onebite/Models/burgerModel.dart';
import 'package:onebite/Models/desertModel.dart';
import 'package:onebite/Models/DrinksModel.dart';
import 'package:onebite/Models/dealsModel.dart';
import 'package:onebite/Repositories/admin/addPizza_repo.dart';
import 'package:onebite/Repositories/admin/addBurger_repo.dart';
import 'package:onebite/Repositories/admin/addDrinks_repo.dart';
import 'package:onebite/Repositories/admin/adddesert_repo.dart';
import 'package:onebite/Repositories/admin/addDeals_repo.dart';

class MenuManagementViewModel extends ChangeNotifier {
  final AddpizzaRepo _pizzaRepo = AddpizzaRepo();
  final AddBurgerRepo _burgerRepo = AddBurgerRepo();
  final AddDrinkRepo _drinkRepo = AddDrinkRepo();
  final AddDesertRepo _desertRepo = AddDesertRepo();
  final AddDealsRepo _dealsRepo = AddDealsRepo();

  bool _loading = false;
  bool get loading => _loading;

  setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  // Streams
  Stream<List<PizzaModel>> get pizzas => _pizzaRepo.getPizzas();
  Stream<List<BurgerModel>> get burgers => _burgerRepo.getBurgers();
  Stream<List<DrinksModel>> get drinks => _drinkRepo.getDrinks();
  Stream<List<DesertModel>> get deserts => _desertRepo.getDeserts();
  Stream<List<DealsModel>> get deals => _dealsRepo.getDeals();

  // Delete methods
  Future<bool> deletePizza(String id) async => await _pizzaRepo.deletePizza(id);
  Future<bool> deleteBurger(String id) async => await _burgerRepo.deleteBurger(id);
  Future<bool> deleteDrink(String id) async => await _drinkRepo.deleteDrink(id);
  Future<bool> deleteDesert(String id) async => await _desertRepo.deleteDesert(id);
  Future<bool> deleteDeal(String id) async => await _dealsRepo.deleteDeal(id);

  // Update methods
  Future<bool> updatePizza(PizzaModel pizza) async => await _pizzaRepo.updatePizza(pizza);
  Future<bool> updateBurger(BurgerModel burger) async => await _burgerRepo.updateBurger(burger);
  Future<bool> updateDrink(DrinksModel drink) async => await _drinkRepo.updateDrink(drink);
  Future<bool> updateDesert(DesertModel desert) async => await _desertRepo.updateDesert(desert);
  Future<bool> updateDeal(DealsModel deal) async => await _dealsRepo.updateDeal(deal);
}
