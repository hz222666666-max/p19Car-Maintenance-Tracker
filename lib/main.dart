import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'login_page.dart';
import 'home_landing_page.dart';
// first function open when app open
void main() async {
  //prepare flutter before which operation async
  WidgetsFlutterBinding.ensureInitialized();
  //connact the app with flutter,then wait l7d ma finish
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  //start show app
  runApp(const MyApp());
}
//Stateless hone case not change
class MyApp extends StatelessWidget {
  //constructor
  const MyApp({super.key});
  // repeat el build
  @override
  //function build app
  Widget build(BuildContext context) {
    //select shape app ,first screen
    return MaterialApp(
    //remove debug tab red mn foq
      debugShowCheckedModeBanner: false,
      //hear changes we y3ed the build
      home: StreamBuilder<User?>(
        //stream say when login change
        stream: FirebaseAuth.instance.authStateChanges(),
        //function build depend on the state
        builder: (c, s) {
          //if have user ;open home
          if (s.hasData) return const HomeLandingPage();
          //otherwise open LoginPage
          return const LoginPage();
        },
      ),
    );
  }
}
