import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {

  final CollectionReference food =
      FirebaseFirestore.instance.collection('food');

  Stream<QuerySnapshot> getFoodStream() {
    return food
        .where('category'/**, isEqualTo: 'junkfood'**/)
        .orderBy('name')
        .snapshots();
  }


  Future<void> addFood(String name, String price, String category) {
    return food.add({
      'name': name,
      'price': price,
      'category': category,  
      'timestamp': Timestamp.now(),
    });
  }

  
  Future<void> updateFood(
      String docID, String name, String price, String category) {
    return food.doc(docID).update({
      'name': name,
      'price': price,
      'category': category,   
      'timestamp': Timestamp.now(),
    });
  }

  
  Future<void> deleteFood(String docID) {
    return food.doc(docID).delete();
  }
}
