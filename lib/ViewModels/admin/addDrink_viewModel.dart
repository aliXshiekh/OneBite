import 'package:flutter/cupertino.dart';
import 'package:onebite/Models/DrinksModel.dart';
import 'package:onebite/Repositories/admin/addDrinks_repo.dart';

import '../../Utils/utils.dart';

class AddDrinkViewModel extends ChangeNotifier{
  final repo=AddDrinkRepo();

  Future<bool>addDrinks(DrinksModel newDrink,BuildContext context)async{

      bool success=await repo.addDrink(newDrink);
      if(success){
        Utils.flushToastSuccess(context, 'drink added seccessfully');
      }else{
        Utils.flushToastError(context, 'there occur error in adding drink');
      }
      return success;
  }

  Stream<List<DrinksModel>>getDrinks(){
    return repo.getDrinks();
  }
}