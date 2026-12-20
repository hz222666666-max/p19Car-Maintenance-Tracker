import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';             // know men user dakhel
import 'package:cloud_firestore/cloud_firestore.dart';                       //data base
// screen state this have condition change
 class AddCarPage extends StatefulWidget {
   //constractor el screen
  const AddCarPage({super.key});
  //repeat definition function alredy here in flutter
  @override
  //flutter calling to make state
  State<AddCarPage> createState() => _AddCarPageState();
}
//- private to this file only
class _AddCarPageState extends State<AddCarPage> {
  //text write in name part
  final name = TextEditingController();
  final model = TextEditingController();
  final year = TextEditingController();
  // async inside it operating waited ,exmp saved
  Future<void> save() async {
    //add new document in collection car
    await FirebaseFirestore.instance.collection('cars').add({
      //take txt n remve el zyadat or(spaces)
      'name': name.text.trim(),
      'model': model.text.trim(),
      'year': year.text.trim(),
      // email el user to make car bta3to
      'owner': FirebaseAuth.instance.currentUser?.email,
    });
    // if screen stil here, back step with not problem,error
    if (mounted) Navigator.pop(context);
  }
//repeat defintion el build
  @override
  //function that draw screen
  Widget build(BuildContext context) {
    //haykal asasy
    return Scaffold(
      // bar at top,address my car
      appBar: AppBar(title: const Text('Add Car')),
      // space around constant
      body: Padding(
        //distance 20 pixel in every side
        padding: const EdgeInsets.all(20),
        // mk element t7t ba3d in column
        child: Column(
         //element inside column
          children: [
            //here write name of car
            TextField(
              //tied with controller name
                controller: name,
                // word apper inside it
                decoration: const InputDecoration(labelText: 'Car name')),

            TextField(
                controller: model,
                decoration: const InputDecoration(labelText: 'Model')),
            TextField(
                controller: year,
                //key board output number only
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Year')),
            const SizedBox(height: 20),    //space 20 pixel
            //button put on her make save
            ElevatedButton(onPressed: save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
