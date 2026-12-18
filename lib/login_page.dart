import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
//register page
import 'register_page.dart';

//login screen : email and password
class LoginPage extends StatefulWidget {
  //constructor
  const LoginPage({super.key});
  //repeat createState
  @override
  State<LoginPage> createState() => _LoginPageState();
}
class _LoginPageState extends State<LoginPage> {
  //hold email write inside
  final email = TextEditingController();
  //hold password write inside
  final pass = TextEditingController();

  //function login
  Future<void> login() async {
    //try code if cause problem take it
    try {
      //check email and password in firebase
      await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email.text.trim(), password: pass.text.trim());
      //if wrong email or password catch in e
    } on FirebaseAuthException catch (e) {
      //if screen close go out
      if (!mounted) return;
      //show small bar under with error
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message ?? 'Error')));
    }
  }

  //repeat build
  @override
  //function draw screen
  Widget build(BuildContext context) {
    //haykal asasy
    return Scaffold(
      //bar at top , address Login
      appBar: AppBar(title: const Text('Login')),
      //spaces around content
      body: Padding(
        //20 pixel in every side
        padding: const EdgeInsets.all(20),
        //elements under each other
        child: Column(
          //put elements in center of screen
          mainAxisAlignment: MainAxisAlignment.center,
          //list of items
          children: [
            //field email
            TextField(
              //bind to email
                controller: email,
                //word inside field
                decoration: const InputDecoration(labelText: 'Email')),
            //field password
            TextField(
              //bind to pass
                controller: pass,
                //show stars not letters
                obscureText: true,
                //word inside field
                decoration: const InputDecoration(labelText: 'Password')),
            //space 20 pixel
            const SizedBox(height: 20),
            //button login , call function login
            ElevatedButton(onPressed: login, child: const Text('Login')),
            //small text button open register page
            TextButton(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => RegisterPage())),
                //word write here
                child: const Text('Go to Register')),
          ],
        ),
      ),
    );
  }
}
