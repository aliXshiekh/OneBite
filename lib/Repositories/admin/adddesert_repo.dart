import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:onebite/Models/DrinksModel.dart';
import 'package:onebite/Models/desertModel.dart';

class AddDesertRepo{
  final _firestore=FirebaseFirestore.instance;
  final String _collection='Desert';

  Future<bool>addDesert(DesertModel newDesert)async{
    try{
      await _firestore.collection(_collection).add(newDesert.toJson());
      return true;
    }catch(e){
      return false;
    }
  }

  Stream<List<DesertModel>>getDeserts(){
    return _firestore.collection(_collection).orderBy('createdAt',descending: true).snapshots()
        .map((snapshot){
      return snapshot.docs.map((doc){
        return DesertModel.fromJson(doc.data(),doc.id);
      }).toList();
    });
  }

  Future<bool> updateDesert(DesertModel desert) async {
    try {
      await _firestore.collection(_collection).doc(desert.id).update(desert.toJson());
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteDesert(String id) async {
    try {
      await _firestore.collection(_collection).doc(id).delete();
      return true;
    } catch (e) {
      return false;
    }
  }
}