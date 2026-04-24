import 'package:flutter/cupertino.dart';
import '../../Models/desertModel.dart';
import '../../Repositories/admin/adddesert_repo.dart';
import '../../Utils/utils.dart';

class AddDesertViewModel extends ChangeNotifier{
  final repo=AddDesertRepo();

  Future<bool>addDesert(DesertModel newDesert,BuildContext context)async{

    bool success=await repo.addDesert(newDesert);
    if(success){
      Utils.flushToastSuccess(context, 'desert added seccessfully');
    }else{
      Utils.flushToastError(context, 'there occur error in adding desert');
    }
    return success;
  }

  Stream<List<DesertModel>>getDesert(){
    return repo.getDeserts();
  }
}