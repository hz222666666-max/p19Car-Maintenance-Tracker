import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
//add service form
import 'add_service_page.dart';
// Maintenance Records screen: the saved records of one car, newest first,
// with the total expenses. The Add Service button opens the form.
//turn cost text into number , null if not clear.
double? parseCost(dynamic value) {
  //take cost as text without spaces
  var s = (value ?? '').toString().trim();
  //empty , no number
  if (s.isEmpty) return null;
  //arabic numbers
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  //persian numbers
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  //change arabic and persian numbers to english
  for (var i = 0; i < 10; i++) {
    s = s.replaceAll(arabic[i], i.toString());
    s = s.replaceAll(persian[i], i.toString());
  }
  //arabic dot and comma to english
  s = s.replaceAll('٫', '.').replaceAll('٬', '');
  //remove all spaces
  s = s.replaceAll(RegExp(r'\s'), '');
  //starts with dot : add 0 before
  if (s.startsWith('.')) s = '0' + s;
  //ends with dot : remove it
  if (s.endsWith('.')) s = s.substring(0, s.length - 1);
  //has dot or comma ?
  final hasDot = s.contains('.');
  final hasComma = s.contains(',');
  //has both : the last one is the decimal
  if (hasDot && hasComma) {
    if (s.lastIndexOf('.') > s.lastIndexOf(',')) {
      s = s.replaceAll(',', '');
    } else {
      s = s.replaceAll('.', '').replaceAll(',', '.');
    }
    //only comma
  } else if (hasComma) {
    final parts = s.split(',');
    //more than 1 comma : remove all
    if (parts.length > 2) {
      s = s.replaceAll(',', '');
      //1 comma : maybe decimal
    } else {
      final decimals = parts[1].length;
      //1 or 2 numbers after comma = decimal
      if (decimals == 1 || decimals == 2) {
        s = parts[0] + '.' + parts[1];
        //else not clear
      } else {
        return null;
      }
    }
  }
  //must be numbers only
  if (!RegExp(r'^[0-9]+(\.[0-9]+)?$').hasMatch(s)) return null;
  //turn text to double
  final parsed = double.tryParse(s);
  //not a real number
  if (parsed == null || !parsed.isFinite) return null;
  return parsed;
}

//show money : no decimal if whole number
String money(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

class AddMaintenancePage extends StatelessWidget {
  //id of the car
  final String carId;
  //name of the car , show at top
  final String carName;
  //constructor take id and name,require must send
  AddMaintenancePage({required this.carId, required this.carName});

  //one row : type , date , cost , km 
  Widget recordTile(Map<String, dynamic> m) {
    //row finishing in flutter
    return ListTile(
      //build icon
      leading: Icon(Icons.build),
      //type of maintenance , if not here show empty text
      title: Text((m['type'] ?? '').toString()),
      //date - cost - km under it
      subtitle: Text(
        (m['date'] ?? '').toString() +
            ' - ' +
            (m['cost'] ?? '').toString() +
            ' - ' +
            (m['km'] ?? '').toString() +
            ' km',
      ),
    );
  }

  //the body of the screen
  Widget recordsBody(BuildContext context) {
    //take email of user inside now
    final email = FirebaseAuth.instance.currentUser?.email;
    //no user , show text
    if (email == null) {
      return Center(child: Text('Not signed in'));
    }
    //listen to records of this car
    return StreamBuilder<QuerySnapshot>(
      //stream : records of this user and this car only
      stream: FirebaseFirestore.instance
          .collection('maintenance')
      //2 condition
          .where('owner', isEqualTo: email)
          .where('carId', isEqualTo: carId)
        //recive update when data change
        .snapshots(),
      //rebuild take con,sn :last condition for data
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
        //all records as maps
        final docs = snap.data!.docs
            .map((d) => d.data() as Map<String, dynamic>)
            .toList();
        //sort newest first by createdAt, it el 2 date
        docs.sort((a, b) {
          final ta = a['createdAt'];
          final tb = b['createdAt'];
          if (ta is Timestamp && tb is Timestamp) return tb.compareTo(ta);
          if (ta is Timestamp) return -1;
          if (tb is Timestamp) return 1;
          return 0;
        });
        //total of costs
        var total = 0.0;
        //count of costs we can not read
        var unclear = 0;
        //add every cost ,take cost as text remove spaces
        for (final m in docs) {
          final raw = (m['cost'] ?? '').toString().trim();
          //empty cost skip
          if (raw.isEmpty) continue;
          //change cost w function parscost
          final parsed = parseCost(raw);
          //not a number : count it
          if (parsed == null) {
            unclear++;
            //number : add it
          } else {
            total += parsed;
          }
        }
        //text : 1 record or many records
        final countLabel = docs.length == 1
            ? '1 record'
            : docs.length.toString() + ' records';
        //text for the costs we skipped
        final unclearLabel = unclear == 0
            ? ''
            : (unclear == 1
            ? ' · 1 cost not counted'
            : ' · ' + unclear.toString() + ' costs not counted');
        //list of items
        return ListView(
          //list of items
          children: [
            //card with the total
            Card(
              //space inside card
              child: Padding(
                //12 pixel inside
                padding: EdgeInsets.all(12),
                //elements under each other
                child: Column(
                  //start from left
                  crossAxisAlignment: CrossAxisAlignment.start,
                  //list of texts
                  children: [
                    //total expenses , bold size 16
                    Text(
                      'Total expenses: ' + money(total),
                      style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    //small space
                    SizedBox(height: 4),
                    //number of records and skipped costs
                    Text(countLabel + unclearLabel),
                  ],
                ),
              ),
            ),
            //space 8 pixel
            SizedBox(height: 8),
            //if no records show text , else show rows
            if (docs.isEmpty)
              Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('No records yet')),
              )
            else
            //... put all rows here not a list inside list
              ...docs.map(recordTile),
          ],
        );
      },
    );
  }

  //repeat build
  @override
  //function draw screen
  Widget build(BuildContext context) {
    //haykal asasy
    return Scaffold(
      //bar at top , address and car name
      appBar: AppBar(title: Text('Maintenance Records: ' + carName)),
      //wide round button under , open add service
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddServicePage(carId: carId, carName: carName),
          ),
        ),
        //plus icon
        icon: Icon(Icons.add),
        //word beside icon
        label: Text('Add Service'),
      ),
      //spaces around content , 88 under for the button
      body: Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 88),
        //the body we made above
        child: recordsBody(context),
      ),
    );
  }
}
