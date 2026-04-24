import 'package:flutter/foundation.dart';

class DesertDetailViewModel extends ChangeNotifier{
  int _quantity=1;
  int get quantity=>_quantity;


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

    return price*_quantity;
  }
  void reset() {
    _quantity = 1;
    notifyListeners();
  }
}