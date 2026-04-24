import 'package:flutter/cupertino.dart';
import 'package:onebite/Models/dealsModel.dart';
import 'package:onebite/Repositories/admin/addDeals_repo.dart';
import 'package:onebite/Utils/utils.dart';

class AddDealsViewModel extends ChangeNotifier{
  final repo=AddDealsRepo();
  Future<bool?>addnewDeal(DealsModel deal,BuildContext context)async{
    bool success=await repo.addnewdeal(deal);
    if(success){
      Utils.flushToastSuccess(context, 'Deal added successfully');
    }else{
      Utils.flushToastError(context, 'there occur an error in loading data to firestore');
    }
    return success;
  }

  Stream<List<DealsModel>>fetchdeals(){
    return repo.getDeals();
  }


}