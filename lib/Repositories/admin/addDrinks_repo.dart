import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:onebite/Models/DrinksModel.dart';

class AddDrinkRepo{
  final _firestore=FirebaseFirestore.instance;
  final String _collection='Drinks';

  Future<bool>addDrink(DrinksModel newDrink)async{
    try{
      await _firestore.collection(_collection).add(newDrink.toJson());
      return true;
    }catch(e){
      return false;
    }
  }

  Stream<List<DrinksModel>>getDrinks(){
    return _firestore.collection(_collection).snapshots()
        .map((snapshot){
          return snapshot.docs.map((doc){
            final data=doc.data();
            data['id']=doc.id;
            return DrinksModel.fromJson(data);
          }).toList();
    });
  }

  Future<bool> updateDrink(DrinksModel drink) async {
    try {
      await _firestore.collection(_collection).doc(drink.id).update(drink.toJson());
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteDrink(String id) async {
    try {
      await _firestore.collection(_collection).doc(id).delete();
      return true;
    } catch (e) {
      return false;
    }
  }
}