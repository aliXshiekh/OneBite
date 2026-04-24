import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:onebite/Models/dealsModel.dart';

class AddDealsRepo{
  final FirebaseFirestore _firestore=FirebaseFirestore.instance;
  final String _collection='deals';

  Future<bool>addnewdeal(DealsModel newdeal)async{
    try{
      await _firestore.collection(_collection).add(newdeal.toMap());

      return true;
    }catch(e){
      return false;
    }
  }
  Stream<List<DealsModel>>getDeals(){
    return _firestore.collection(_collection).orderBy('createdAt',descending: true).snapshots()
        .map((snapshot){
          return snapshot.docs.map((doc){
            return DealsModel.fromMap(doc.data(), doc.id);
          }).toList();
    });
  }

  Future<bool> updateDeal(DealsModel deal) async {
    try {
      await _firestore.collection(_collection).doc(deal.id).update(deal.toMap());
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteDeal(String id) async {
    try {
      await _firestore.collection(_collection).doc(id).delete();
      return true;
    } catch (e) {
      return false;
    }
  }
}