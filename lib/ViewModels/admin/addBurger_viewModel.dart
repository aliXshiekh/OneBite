import 'package:flutter/cupertino.dart';
import 'package:onebite/Models/burgerModel.dart';
import 'package:onebite/Repositories/admin/addBurger_repo.dart';
import 'package:onebite/Utils/utils.dart';

class AddburgerViewmodel extends ChangeNotifier{
  final repo=AddBurgerRepo();
  Future<bool?>addNewBurger(BurgerModel newBurger,BuildContext context)async{
    bool success=await repo.addnewBurger(newBurger);
    if(success){
      Utils.flushToastSuccess(context, 'Deal added successfully');
    }else{
      Utils.flushToastError(context, 'there occur an error in loading data to firestore');
    }
    return success;
  }

  Stream<List<BurgerModel>>fetchBurgers(){
    return repo.getBurgers();
  }


}