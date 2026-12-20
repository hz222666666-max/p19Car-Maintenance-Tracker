import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
//cars page
import 'home_page.dart';
//profile page
import 'profile_page.dart';
//reminders page
import 'reminders_page.dart';
//api service for the dollar rate
import 'currency_service.dart';

//landing screen after login : cars , reminders , profile
class HomeLandingPage extends StatelessWidget {
  //constructor
  const HomeLandingPage({super.key});

  //one row in the menu : icon , title , small text , page
  Widget menuTile(BuildContext context, IconData icon, String title,
      String subtitle, Widget page) {
    //row with icon and text and arrow
    return ListTile(
      //icon at start
      leading: Icon(icon),
      //main title
      title: Text(title),
      //small text under title
      subtitle: Text(subtitle),
      //arrow at end
      trailing: Icon(Icons.chevron_right),
      //on tap open the page
      onTap: () =>
          Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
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
      //bar at top , address Home
      appBar: AppBar(title: Text('Home')),
      //spaces around content
      body: Padding(
        //16 pixel in every side
        padding: EdgeInsets.all(16),
        //scrollable list
        child: ListView(
          //list of items
          children: [
            //card with app name and email
            Card(
              //space inside card
              child: Padding(
                //16 pixel inside
                padding: EdgeInsets.all(16),
                //elements under each other
                child: Column(
                  //start from left
                  crossAxisAlignment: CrossAxisAlignment.start,
                  //list of texts
                  children: [
                    //app name , bold size 18
                    Text(
                      'Car Maintenance Tracker',
                      style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    //small space 4 pixel
                    SizedBox(height: 4),
                    //email , or not signed in
                    Text(email ?? 'Not signed in'),
                  ],
                ),
              ),
            ),
            //space 16 pixel
            SizedBox(height: 16),
            //card with live dollar price from the api
            CurrencyCard(),
            //space 16 pixel
            SizedBox(height: 16),
            //card with the 3 menu rows
            Card(
              //rows under each other
              child: Column(
                children: [
                  //row open cars page
                  menuTile(context, Icons.directions_car, 'My Vehicles',
                      'Your cars and their service history', HomePage()),
                  //line between rows
                  Divider(height: 1),
                  //row open reminders page
                  menuTile(context, Icons.notifications_active, 'Reminders',
                      'Next service date for each car', RemindersPage()),
                  //line between rows
                  Divider(height: 1),
                  //row open profile page
                  menuTile(context, Icons.person, 'Profile',
                      'Your account and logout', ProfilePage()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//card shows the live dollar price from the api
class CurrencyCard extends StatefulWidget {
  //constructor
  const CurrencyCard({super.key});
  //create state
  @override
  State<CurrencyCard> createState() => _CurrencyCardState();
}

//state : rate and error
class _CurrencyCardState extends State<CurrencyCard> {
  //rate from api
  double? rate;
  //error text if the api failed
  String? error;

  //run once when card opens
  @override
  void initState() {
    super.initState();
    load();
  }

  //call api and update screen
  Future<void> load() async {
    try {
      final r = await CurrencyService.getUsdToEgp();
      if (!mounted) return;
      setState(() {
        rate = r;
        error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => error = 'No internet');
    }
  }

  //function draw card
  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(Icons.attach_money),
        title: Text('Dollar price today'),
        //loading or error or rate
        subtitle: Text(error ??
            (rate == null ? 'Loading...' : '1 USD = ${rate!.toStringAsFixed(2)} EGP')),
        //button ask api again
        trailing: IconButton(icon: Icon(Icons.refresh), onPressed: load),
      ),
    );
  }
}
