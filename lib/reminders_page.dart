import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Lists every car with its next service date, soonest first.
class RemindersPage extends StatelessWidget {
  //constructor
  const RemindersPage({super.key});

  //make date as text year-month-day
  String dateText(DateTime d) {
    //month with 2 numbers
    final m = d.month.toString().padLeft(2, '0');
    //day with 2 numbers
    final day = d.day.toString().padLeft(2, '0');
    //join them
    return d.year.toString() + '-' + m + '-' + day;
  }

  //function open calendar and save the date
  Future<void> pickDate(
      BuildContext context, String carId, String current) async {
    //take messenger before await
    final messenger = ScaffoldMessenger.of(context);
    //date now
    final now = DateTime.now();
    //first year can pick
    final first = DateTime(now.year - 1);
    //last year can pick
    final last = DateTime(now.year + 10);
    //start from old date , or today if no date
    var initial =
        DateTime.tryParse(current) ?? DateTime(now.year, now.month, now.day);
    //keep inside the 2 limits
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;
    //open calendar and wait the pick
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    );
    //user close calendar , stop
    if (picked == null) return;
    //try code if cause problem take it
    try {
      //save next service date in the car document
      await FirebaseFirestore.instance
          .collection('cars')
          .doc(carId)
          .update({'nextServiceDate': dateText(picked)});
      //if cause error catch in e
    } catch (e) {
      //show small bar with error
      messenger.showSnackBar(
        SnackBar(content: Text('Error: ' + e.toString())),
      );
    }
  }

  //one row : car name and next date
  Widget reminderTile(BuildContext context, Map<String, dynamic> car) {
    //id of car
    final carId = (car['id'] ?? '').toString();
    //name of car
    final name = (car['name'] ?? '').toString();
    //date saved as text
    final raw = (car['nextServiceDate'] ?? '').toString().trim();
    //date as DateTime , null if empty
    final due = DateTime.tryParse(raw);
    //text show under name
    var label = 'No date set';
    //color of text
    var color = Colors.black54;
    //if there is a date
    if (due != null) {
      //now
      final now = DateTime.now();
      //today without time
      final today = DateTime(now.year, now.month, now.day);
      //date without time
      final day = DateTime(due.year, due.month, due.day);
      //how many days left
      final days = day.difference(today).inDays;
      //more than 1 day
      if (days > 1) {
        label = dateText(day) + ' - in ' + days.toString() + ' days';
        color = Colors.black87;
        //tomorrow
      } else if (days == 1) {
        label = dateText(day) + ' - tomorrow';
        color = Colors.black87;
        //today
      } else if (days == 0) {
        label = dateText(day) + ' - today';
        color = Colors.red;
        //late 1 day
      } else if (days == -1) {
        label = dateText(day) + ' - overdue by 1 day';
        color = Colors.red;
        //late more than 1 day
      } else {
        label = dateText(day) + ' - overdue by ' + (-days).toString() + ' days';
        color = Colors.red;
      }
    }
    //one row in the list
    return ListTile(
      //bell icon
      leading: Icon(Icons.notifications_active),
      //car name , or Car if empty
      title: Text(name.isEmpty ? 'Car' : name),
      //date text , red if late
      subtitle: Text(label, style: TextStyle(color: color)),
      //button set date
      trailing: TextButton(
        //open calendar
        onPressed: () => pickDate(context, carId, raw),
        //word write here
        child: Text('Set date'),
      ),
    );
  }

  //repeat build
  @override
  //function draw screen
  Widget build(BuildContext context) {
    //take email of user inside now
    final email = FirebaseAuth.instance.currentUser?.email;
    //haykal asasy
    return Scaffold(
      //bar at top , address Reminders
      appBar: AppBar(title: Text('Reminders')),
      //spaces around content
      body: Padding(
        //16 pixel in every side
        padding: EdgeInsets.all(16),
        //if no user show text , else show list
        child: email == null
            ? Center(child: Text('Not signed in'))
        //listen to cars of this user
            : StreamBuilder<QuerySnapshot>(
          //stream : cars where owner = email
          stream: FirebaseFirestore.instance
              .collection('cars')
              .where('owner', isEqualTo: email)
              .snapshots(),
          //rebuild every change
          builder: (context, snap) {
            //if error show it
            if (snap.hasError) {
              return Center(
                child: Text(
                  'Error: ' + snap.error.toString(),
                  textAlign: TextAlign.center,
                ),
              );
            }
            //still loading , show circle
            if (!snap.hasData) {
              return Center(child: CircularProgressIndicator());
            }
            //turn documents into maps with id
            final cars = snap.data!.docs
                .map((d) => <String, dynamic>{
              'id': d.id,
              ...(d.data() as Map<String, dynamic>),
            })
                .toList();
            //no cars , show text
            if (cars.isEmpty) {
              return Center(child: Text('No cars yet'));
            }
            //sort : soonest date first , no date last
            cars.sort((a, b) {
              final da = DateTime.tryParse(
                  (a['nextServiceDate'] ?? '').toString().trim());
              final db = DateTime.tryParse(
                  (b['nextServiceDate'] ?? '').toString().trim());
              if (da == null && db == null) return 0;
              if (da == null) return 1;
              if (db == null) return -1;
              return da.compareTo(db);
            });
            //list of rows
            return ListView(
              children: cars
                  .map((car) => reminderTile(context, car))
                  .toList(),
            );
          },
        ),
      ),
    );
  }
}
