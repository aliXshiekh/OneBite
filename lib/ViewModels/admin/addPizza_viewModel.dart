import 'package:flutter/cupertino.dart';
import 'package:onebite/Models/PizzaModel.dart';
import 'package:onebite/Repositories/admin/addPizza_repo.dart';
import 'package:onebite/Utils/utils.dart';

class AddpizzaViewmodel extends ChangeNotifier{
  final repo=AddpizzaRepo();
  Future<bool?>addnewPizza(PizzaModel newPizza,BuildContext context)async{
    bool success=await repo.addnewdeal(newPizza);
    if(success){
      Utils.flushToastSuccess(context, 'Deal added successfully');
    }else{
      Utils.flushToastError(context, 'there occur an error in loading data to firestore');
    }
    return success;
  }

  Stream<List<PizzaModel>>fetchPizzas(){
    return repo.getPizzas();
  }


}