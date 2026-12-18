import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
//Stateless hone case not change
class ProfilePage extends StatelessWidget {
  //constructor
  const ProfilePage({super.key});
//function send email reset password
  Future<void> resetPassword(BuildContext context) async {
    //get the user inside it currently
    final user = FirebaseAuth.instance.currentUser;
    //take email ,or not have user cause null
    final email = user?.email;
    //out the function
    if (email == null) return;
    //try code if cause probem take it
    try {
      //send email with link to reset password
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      //if screen close go out
      if (!context.mounted) return;
      //show small tap under
      ScaffoldMessenger.of(context).showSnackBar(
        //write that link send to email
        SnackBar(content: Text('Reset link sent to ' + email)),
      );
      //if cause error catch in e
    } catch (e) {
      //if screen close go out
      if (!context.mounted) return;
      //show inorrect bar
      ScaffoldMessenger.of(context).showSnackBar(
        //text error zat nafso
        SnackBar(content: Text('Error: ' + e.toString())),
      );
    }
  }
//function logout
  Future<void> logout(BuildContext context) async {
    // make out user from firebase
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
    //take user to show email
    final user = FirebaseAuth.instance.currentUser;
    //haykal asasy
    return Scaffold(
      // bar at top,address profile
    appBar: AppBar(title: Text('Profile')),
      //spaces around constant
      body: Padding(
        //16 pixel in every side
        padding: EdgeInsets.all(16),
        //mk element t7t ba3d
        child: Column(
          // make element show at all screen
          crossAxisAlignment: CrossAxisAlignment.stretch,
          //list el element
          children: [
            //icon account,size 90
            Icon(Icons.account_circle, size: 90),
            //space 12 pixel
            SizedBox(height: 12),
            //sentence in center screen
            Text('Signed in as', textAlign: TextAlign.center),
            //small space
            SizedBox(height: 4),
            //text inside user email
            Text(
              //if had no email thats empty
              (user?.email ?? '').toString(),
              //in text
              textAlign: TextAlign.center,
              //bold line size 16
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            // larger void
            SizedBox(height: 28),
            //button to reset password
            ElevatedButton(
              // call resetPassword
              onPressed: () => resetPassword(context),
              //word write here
              child: Text('Reset password'),
            ),
            SizedBox(height: 12),
            // less larger void
            OutlinedButton(
              //call function log out
              onPressed: () => logout(context),
              //word write here
              child: Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }
}
