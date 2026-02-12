import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:wk11/services/firestore_food.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final FirestoreService firestoreService = FirestoreService();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController categoryController = TextEditingController(); 

  void openFoodBox(BuildContext context, {String? docID}) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(docID == null ? "Add Food" : "Update Food"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Food name"),
            ),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(labelText: "Price"),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: categoryController, 
              decoration: const InputDecoration(labelText: "Category"),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              if (docID == null) {
                firestoreService.addFood(
                  nameController.text,
                  priceController.text,
                  categoryController.text,
                );
              } else {
                firestoreService.updateFood(
                  docID,
                  nameController.text,
                  priceController.text,
                  categoryController.text, 
                );
              }

              nameController.clear();
              priceController.clear();
              categoryController.clear(); 
              Navigator.pop(context);
            },
            child: Text(docID == null ? "Add" : "Update"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Food Menu")),

      floatingActionButton: FloatingActionButton(
        onPressed: () => openFoodBox(context),
        child: const Icon(Icons.add),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: firestoreService.getFoodStream(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var foodList = snapshot.data!.docs;

          if (foodList.isEmpty) {
            return const Center(child: Text("No food found"));
          }

          return ListView.builder(
            itemCount: foodList.length,
            itemBuilder: (context, index) {
              DocumentSnapshot document = foodList[index];
              String docID = document.id;

              Map<String, dynamic> data =
                  document.data() as Map<String, dynamic>;

              String name = data['name'];
              String price = data['price'].toString();
              String category = data['category'] ?? '';

              return ListTile(
                title: Text(name),
                subtitle: Text("฿$price  |  $category"),

                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    
                    IconButton(
                      icon: const Icon(Icons.settings),
                      onPressed: () {
                        nameController.text = name;
                        priceController.text = price;
                        categoryController.text = category;

                        openFoodBox(context, docID: docID);
                      },
                    ),

                    
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text("Confirm Delete"),
                            content: Text("Delete \"$name\" ?"),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text("Cancel"),
                              ),
                              TextButton(
                                onPressed: () {
                                  firestoreService.deleteFood(docID);
                                  Navigator.pop(context);
                                },
                                child: const Text(
                                  "Delete",
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
