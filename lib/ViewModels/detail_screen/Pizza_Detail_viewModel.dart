import 'package:flutter/foundation.dart';

class PizzaDetailViewModel extends ChangeNotifier{
  int _quantity=1;
  int get quantity=>_quantity;
  bool _extraCheese=false;
  bool get extraCheese=>_extraCheese;

  void setCheckBox(bool value){
    _extraCheese=value;
    notifyListeners();
  }
  void subQuantity(){
     if(_quantity>1){
       _quantity--;
       notifyListeners();
     }
  }
  void addQuantity(){
    _quantity++;
    notifyListeners();
  }
  double calculateTotal(String basePrice){
    double price=double.tryParse(basePrice)??0;
    double extraCheese=_extraCheese?1.0:0.0;
    return (price+extraCheese)*_quantity;
  }
  void reset() {
    _quantity = 1;
    _extraCheese = false;
    notifyListeners();
  }

}