import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
//stateful screen have variable changes
class RegisterPage extends StatefulWidget {
  //constractor el screen
  const RegisterPage({super.key});
  //rapeat definition function in flutter
  @override
  //flutter calls to make state
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  //take writted email
  final email = TextEditingController();
  final pass = TextEditingController();
//async becouse log in wait firebase
  Future<void> register() async {
    //try code if cause probem take it
    try {
      //make new acc w password,email
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        //take 2 value after remove distance
          email: email.text.trim(), password: pass.text.trim());
      //codition if succes lock screen and return
      if (mounted) Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      //if incorrect
      if (!mounted) return;
      // beymsk el screen to show message
      ScaffoldMessenger.of(context)
      //nothig error
          .showSnackBar(SnackBar(content: Text(e.message ?? 'Error')));
    }
  }
//defind build
  @override
  //function draw screen
  Widget build(BuildContext context) {
    //haykal asassy
    return Scaffold(
      //bar at top,address register
      appBar: AppBar(title: const Text('Register')),
      // mk distance
      body: Padding(
        //distance 20 pixel in every side
        padding: const EdgeInsets.all(20),
       // mk element t7t ba3d in column
        child: Column(
          //mk element in center
          mainAxisAlignment: MainAxisAlignment.center,
          //list el element
          children: [
            //list el element
            TextField(
              //location to write email
                controller: email,
                //word appear inside it
                decoration: const InputDecoration(labelText: 'Email')),
            //locate write password
            TextField(
              //tied with password controller
                controller: pass,
                //apper pass *
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password')),
            //space 20 pixel
            const SizedBox(height: 20),
            // button login,call register function
            ElevatedButton(onPressed: register, child: const Text('Register')),
            //txt button
            TextButton(
              //when press on it ,return previous screen
                onPressed: () => Navigator.pop(context),
                // word written el word writen aleya
                child: const Text('Go to Login')),
          ],
        ),
      ),
    );
  }
}