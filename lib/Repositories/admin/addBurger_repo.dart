import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:onebite/Models/PizzaModel.dart';
import 'package:onebite/Models/burgerModel.dart';

class AddBurgerRepo{
  final FirebaseFirestore _firestore=FirebaseFirestore.instance;
  final String _collection='burgers';

  Future<bool>addnewBurger(BurgerModel newBurger)async{
    try{
      await _firestore.collection(_collection).add(newBurger.toJson());

      return true;
    }catch(e){
      return false;
    }
  }
  Stream<List<BurgerModel>>getBurgers(){
    return _firestore.collection(_collection).orderBy('createdAt',descending: true).snapshots()
        .map((snapshot){
      return snapshot.docs.map((doc){
        return BurgerModel.fromJson(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<bool> updateBurger(BurgerModel burger) async {
    try {
      await _firestore.collection(_collection).doc(burger.id).update(burger.toJson());
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteBurger(String id) async {
    try {
      await _firestore.collection(_collection).doc(id).delete();
      return true;
    } catch (e) {
      return false;
    }
  }
}