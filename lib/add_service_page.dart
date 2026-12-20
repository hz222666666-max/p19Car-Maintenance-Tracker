import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Add Service screen: the form that saves one maintenance record for one car.
class AddServicePage extends StatefulWidget {
  //id of the car we add service for
  final String carId;
  //name of the car , show at top
  final String carName;
  //constructor take id and name
  AddServicePage({required this.carId, required this.carName});

  //repeat createState
  @override
  State<AddServicePage> createState() => _AddServicePageState();
}

class _AddServicePageState extends State<AddServicePage> {
  //hold maintenance type
  final typeController = TextEditingController();
  //hold date
  final dateController = TextEditingController();
  //hold cost
  final costController = TextEditingController();
  //hold kilometers
  final kmController = TextEditingController();
  //true while saving
  bool loading = false;

  //repeat dispose
  @override
  //call one time when screen close
  void dispose() {
    //nfdei the 4 controllers 1,1,1,1
    typeController.dispose();
    dateController.dispose();
    costController.dispose();
    kmController.dispose();
    //must call parent last to clean
    super.dispose();
  }

  //function save one record
  Future<void> saveRecord() async {
    //if type empty show message and stop
    if (typeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Enter maintenance type')),
      );
      return;
    }
    //rebuild screen , button stop
    setState(() => loading = true);
    //try code if cause problem take it
    try {
      //add new document in maintenance collection
      await FirebaseFirestore.instance.collection('maintenance').add({
        //which car
        'carId': widget.carId,
        //car name for show
        'carName': widget.carName,
        //who made it
        'owner': FirebaseAuth.instance.currentUser?.email,
        //type without spaces
        'type': typeController.text.trim(),
        //date without spaces
        'date': dateController.text.trim(),
        //cost without spaces
        'cost': costController.text.trim(),
        //kilometers without spaces
        'km': kmController.text.trim(),
        //time from server not from phone for range
        'createdAt': FieldValue.serverTimestamp(),
      });
      //if screen close go out
      if (!mounted) return;
      //button work again
      setState(() => loading = false);
      //go back to last screen
      Navigator.pop(context);
      //if cause error catch in  var e
    } catch (e) {
      //if screen close go out
      if (!mounted) return;
      //button work again
      setState(() => loading = false);
      //show small bar with error wither error text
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
      //bar at top , address Add Service and car name
      appBar: AppBar(title: Text('Add Service: ' + widget.carName)),
      //spaces around content
      body: Padding(
        //16 pixel in every side
        padding: EdgeInsets.all(16),
        //scrollable list when opp
        child: ListView(
          //list of items
          children: [
            //field maintenance type
            TextField(
              //bind  with to type controller
              controller: typeController,
              //word inside field
              decoration:
              InputDecoration(labelText: 'Maintenance type (oil, brakes...)'),
            ),
            //field date
            TextField(
              //bind to date controller
              controller: dateController,
              //word inside field
              decoration: InputDecoration(labelText: 'Date (2026-12-10)'),
            ),
            //field cost
            TextField(
              //bind to cost controller
              controller: costController,
              //number keyboard only
              keyboardType: TextInputType.number,
              //word inside field
              decoration: InputDecoration(labelText: 'Cost'),
            ),
            //field kilometers
            TextField(
              //bind to km controller
              controller: kmController,
              //number keyboard only
              keyboardType: TextInputType.number,
              //word inside field
              decoration: InputDecoration(labelText: 'Kilometers'),
            ),
            //space 16 pixel
            SizedBox(height: 16),
            //button save
            ElevatedButton(
              //if loading stop the button
              onPressed: loading ? null : saveRecord,
              //word change while saving
              child: Text(loading ? 'Saving...' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}
