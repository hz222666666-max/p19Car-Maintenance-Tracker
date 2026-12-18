import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
//add car page
import 'add_car_page.dart';
//maintenance records page
import 'add_maintenance_page.dart';
//edit car page
import 'edit_car_page.dart';
//profile page
import 'profile_page.dart';
//reminders page
import 'reminders_page.dart';
//my cars screen : list of cars , add , edit , delete
class HomePage extends StatelessWidget {
  //constructor
  const HomePage({super.key});

  //function logout
  Future<void> logout(BuildContext context) async {
    //make out user from firebase
    await FirebaseAuth.instance.signOut();
    //if screen close go out
    if (!context.mounted) return;
    //return all screen from last to first
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  //repeat build
  @override
  //function draw screen
  Widget build(BuildContext context) {
    //take user inside now
    final user = FirebaseAuth.instance.currentUser;
    //haykal asasy
    return Scaffold(
      //bar at top , address My Cars
      appBar: AppBar(
        title: const Text('My Cars'),
        //icons at end of bar
        actions: [
          //bell icon open reminders
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RemindersPage()),
            ),
          ),
          //person icon open profile
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ProfilePage())),
          ),
          //logout icon
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => logout(context),
          ),
        ],
      ),
      //round button under , open add car
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const AddCarPage())),
        //plus icon
        child: const Icon(Icons.add),
      ),
      //listen to cars of this user
      body: StreamBuilder<QuerySnapshot>(
        //stream : cars where owner = email
        stream: FirebaseFirestore.instance
            .collection('cars')
            .where('owner', isEqualTo: user?.email)
            .snapshots(),
        //rebuild every change
        builder: (context, snap) {
          //still loading , show circle
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          //all documents
          final docs = snap.data!.docs;
          //no cars , show text
          if (docs.isEmpty) {
            return const Center(child: Text('No cars yet'));
          }
          //list of rows
          return ListView(
            //one row for every car
            children: docs.map((d) {
              //car data
              final m = d.data() as Map<String, dynamic>;
              //one row
              return ListTile(
                //car icon
                leading: const Icon(Icons.directions_car),
                //car name
                title: Text((m['name'] ?? '').toString()),
                //model and year under name
                subtitle: Text('${m['model']} - ${m['year']}'),
                //tap open maintenance records of this car
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddMaintenancePage(
                      carId: d.id,
                      carName: (m['name'] ?? '').toString(),
                    ),
                  ),
                ),
                //menu with edit and delete
                trailing: PopupMenuButton<String>(
                  //what happen for every choice
                  onSelected: (value) {
                    //edit : open edit page with car data
                    if (value == 'edit') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditCarPage(carId: d.id, car: m),
                        ),
                      );
                      //delete : ask first then delete
                    } else if (value == 'delete') {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          //title of the question
                          title: Text('Delete car?'),
                          //car name inside question
                          content: Text('Delete ' + (m['name'] ?? '').toString() + '?'),
                          //2 buttons
                          actions: [
                            //cancel : close only
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: Text('Cancel'),
                            ),
                            //delete : close then remove document
                            TextButton(
                              onPressed: () async {
                                Navigator.pop(ctx);
                                await FirebaseFirestore.instance
                                    .collection('cars')
                                    .doc(d.id)
                                    .delete();
                              },
                              child: Text('Delete'),
                            ),
                          ],
                        ),
                      );
                    }
                  },
                  //the 2 choices in the menu
                  itemBuilder: (context) => [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
