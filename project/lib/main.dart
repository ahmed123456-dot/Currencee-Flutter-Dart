


import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:project/Currencies.dart';
import 'package:project/Feedback.dart';
import 'package:project/Home.dart';

import 'package:project/history.dart';
import 'package:project/Signup.dart';


import 'package:project/contact.dart';
import 'package:project/editprofile.dart';
import 'package:project/faqs.dart';

import 'package:project/firebase_options.dart';
import 'package:project/liked.dart';
import 'package:project/notifiaction.dart';
import 'package:project/profile.dart';
import 'package:project/search.dart';
import 'package:project/trend.dart';

import 'package:shared_preferences/shared_preferences.dart';



void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  String? email = await _getSavedEmail();
  String? name = await _getSavedName();
  String? id = await _getSavedId();
  String? yourcurrency = await _getSavedCurrency();
  String? username = await _getSavedusername();
  String? contact = await _getSavedcontact();


  runApp(MyApp(isLoggedIn: email != null, email: email, name: name,id: id,yourcurrency: yourcurrency,userName: username,contact: contact,));
}
 Future<String?> _getSavedEmail() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool('isLoggedIn') ?? false ? prefs.getString('email') : null;
}

// ✅ Static method for getting name
Future<String?> _getSavedName() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool('isLoggedIn') ?? false ? prefs.getString('Name') : null;
}
Future<String?> _getSavedId() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool('isLoggedIn') ?? false ? prefs.getString('id') : null;
}
Future<String?> _getSavedCurrency() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool('isLoggedIn') ?? false ? prefs.getString('Your_Currency') : null;
}
Future<String?> _getSavedusername() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool('isLoggedIn') ?? false ? prefs.getString('User_Name') : null;
}
Future<String?> _getSavedcontact() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool('isLoggedIn') ?? false ? prefs.getString('Contact') : null;
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  final String? email;
  final String? name;
  final String? id;
  final String? yourcurrency;
  final String? userName;
 
  final String? query;
  final String? contact;
 
  const MyApp({Key? key, required this.isLoggedIn, this.email, this.name,this.query,this.id,this.yourcurrency,this.userName,this.contact}) : super(key: key);


  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
        home: isLoggedIn ? Home(email: email, name: name,id: id, yourcurrency:yourcurrency,username: userName) : Login(),
      routes: {
        
        '/signup':(context)=> Signup(),
        '/login':(context)=> Login(),
        
        
        '/contact':(context)=> isLoggedIn ? Contact(email: email, name: name,id: id, yourcurrency:yourcurrency,) : Login(),
        '/currencies':(context)=> isLoggedIn ? Currencies(email: email, name: name,id:id,yourcurrency:yourcurrency) : Login(),
        '/feedback':(context)=> isLoggedIn ? feedback(email: email, name: name,id: id, yourcurrency:yourcurrency,) : Login(),
        '/search':(context)=> isLoggedIn ? Search(email: email, name: name,id: id,query: query,yourcurrency: yourcurrency,) : Login(),
        '/like':(context)=> isLoggedIn ? Liked(email: email, name: name,id: id, yourcurrency:yourcurrency,) : Login(),
        '/save':(context)=> isLoggedIn ? history(email: email, name: name,id: id,yourcurrency: yourcurrency,) : Login(),
        '/profile':(context)=> isLoggedIn ? Profile(email: email, name: name,id: id, yourcurrency:yourcurrency,username: userName,contact: contact) : Login(),
        '/editprofile':(context)=> isLoggedIn ? EditProfile(email: email, name: name,id: id, yourcurrency:yourcurrency,username: userName,contact: contact) : Login(),
        '/trend':(context)=> isLoggedIn ? Mytrend(email: email, name: name,id: id, yourcurrency:yourcurrency) : Login(),
        '/faqs':(context)=> isLoggedIn ? MyFaq(email: email, name: name,id: id, yourcurrency:yourcurrency) : Login(),
        '/notifiaction':(context)=> isLoggedIn ?  alert(email: email, name: name,id: id, yourcurrency:yourcurrency,username: userName) : Login(),
      
        
        

        
        
        
       
       
      },
    );
  }
}

