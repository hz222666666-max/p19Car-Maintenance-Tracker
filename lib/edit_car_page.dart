import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

//edit screen : take car data and change it
class EditCarPage extends StatefulWidget {
  //id of the car we edit
  final String carId;
  //car data coming from last screen
  final Map<String, dynamic> car;
  //constructor take id and data
  EditCarPage({required this.carId, required this.car});

  //repeat createState
  @override
  State<EditCarPage> createState() => _EditCarPageState();
}

class _EditCarPageState extends State<EditCarPage> {
  //late : fill it later in initState
  late TextEditingController nameController;
  late TextEditingController modelController;
  late TextEditingController yearController;
  //true while saving
  bool loading = false;

  //repeat initState
  @override
  //run one time before build
  void initState() {
    //must call parent first
    super.initState();
    //put old name inside field
    nameController = TextEditingController(text: (widget.car['name'] ?? '').toString());
    //put old model inside field
    modelController = TextEditingController(text: (widget.car['model'] ?? '').toString());
    //put old year inside field
    yearController = TextEditingController(text: (widget.car['year'] ?? '').toString());
  }

  //function update car
  Future<void> updateCar() async {
    //rebuild screen , button stop
    setState(() => loading = true);
    //try code if cause problem take it
    try {
      //update same document not new one
      await FirebaseFirestore.instance.collection('cars').doc(widget.carId).update({
        //new name without spaces
        'name': nameController.text.trim(),
        //new model without spaces
        'model': modelController.text.trim(),
        //new year without spaces
        'year': yearController.text.trim(),
      });
      //if screen close go out
      if (!mounted) return;
      //go back to last screen
      Navigator.pop(context);
      //if cause error catch in e
    } catch (e) {
      //if screen close go out
      if (!mounted) return;
      //button work again
      setState(() => loading = false);
      //show small bar with error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ' + e.toString())),
      );
    }
  }

  //repeat build
  @override
  //function draw screen
  Widget build(BuildContext context) {
    //haykal asasy
    return Scaffold(
      //bar at top , address Edit Car
      appBar: AppBar(title: Text('Edit Car')),
      //spaces around content
      body: Padding(
        //16 pixel in every side
        padding: EdgeInsets.all(16),
        //elements under each other
        child: Column(
          //make element show at all screen
          crossAxisAlignment: CrossAxisAlignment.stretch,
          //list of items
          children: [
            //field car name
            TextField(
              //bind to name controller
              controller: nameController,
              //word inside field
              decoration: InputDecoration(labelText: 'Car name'),
            ),
            //field model
            TextField(
              //bind to model controller
              controller: modelController,
              //word inside field
              decoration: InputDecoration(labelText: 'Model'),
            ),
            //field year
            TextField(
              //bind to year controller
              controller: yearController,
              //number keyboard only
              keyboardType: TextInputType.number,
              //word inside field
              decoration: InputDecoration(labelText: 'Year'),
            ),
            //space 20 pixel
            SizedBox(height: 20),
            //button update
            ElevatedButton(
              //if loading stop the button
              onPressed: loading ? null : updateCar,
              //word change while saving
              child: Text(loading ? 'Updating...' : 'Update'),
            ),
          ],
        ),
      ),
    );
  }
}
