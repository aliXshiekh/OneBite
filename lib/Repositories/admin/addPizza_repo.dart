import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:onebite/Models/PizzaModel.dart';

class AddpizzaRepo{
  final FirebaseFirestore _firestore=FirebaseFirestore.instance;
  final String _collection='pizzas';

  Future<bool>addnewdeal(PizzaModel newPizza)async{
    try{
      await _firestore.collection(_collection).add(newPizza.toJson());

      return true;
    }catch(e){
      return false;
    }
  }
  Stream<List<PizzaModel>>getPizzas(){
    return _firestore.collection(_collection).orderBy('createdAt',descending: true).snapshots()
        .map((snapshot){
      return snapshot.docs.map((doc){
        return PizzaModel.fromJson(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<bool> updatePizza(PizzaModel pizza) async {
    try {
      await _firestore.collection(_collection).doc(pizza.id).update(pizza.toJson());
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deletePizza(String id) async {
    try {
      await _firestore.collection(_collection).doc(id).delete();
      return true;
    } catch (e) {
      return false;
    }
  }
}