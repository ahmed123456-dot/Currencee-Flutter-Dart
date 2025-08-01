import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:project/Home.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  String errorpasswordmeassage = "";
  String errormailmeassage = "";
  var emailcontrller = TextEditingController();
  var passwordcontroller = TextEditingController();
  var namecontroller = TextEditingController();
  var usernamecontroller = TextEditingController();
  var conatactcontroller = TextEditingController();
  @override
  bool _isObscured = true;
  final _formKey = GlobalKey<FormState>();
  var users = FirebaseFirestore.instance.collection('Users');
  signup() async {
    if (_formKey.currentState!.validate()) {
      // Validate all fields
      {
        try {
          final credential =
              await FirebaseAuth.instance.createUserWithEmailAndPassword(
            email: emailcontrller.text,
            password: passwordcontroller.text,
          );
          await users.add({
            'Name': namecontroller.text,
            'User_Name': usernamecontroller.text,
            'E-Mail': emailcontrller.text,
            'Password': passwordcontroller.text,
            'Contact': conatactcontroller.text,
            'id': credential.user?.uid,
            'Your_Currency': 'USD',
          });

          print("user creted");
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("User Register Successfully...!")));
          Navigator.pushNamed(context, "/login");
        } on FirebaseAuthException catch (e) {
          if (e.code == 'weak-password') {
            print('The password provided is too weak.');
            setState(() {
              errorpasswordmeassage = "Enter a  strong Password *";
            });
          } else if (e.code == 'email-already-in-use') {
            print('The account already exists for that email.');
            setState(() {
              errormailmeassage = "User already register *";
            });
          }
        } catch (e) {
          print(e);
        }

        emailcontrller.clear();
        passwordcontroller.clear();
        namecontroller.clear();
  usernamecontroller.clear();
  conatactcontroller.clear();
      }
    }
  }

  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Just for visibility
      body: Center(
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.all(10.0),
              // Keeps Row at the top
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                                width: 2,
                                color: Color.fromARGB(255, 189, 156, 8)),
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 5),
                          child: Text(
                            "Signup".toUpperCase(),
                            style: GoogleFonts.manrope(
                              textStyle: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                                fontSize: 20,
                                shadows: [
                                  Shadow(
                                    color: Color.fromARGB(255, 189, 156, 8),
                                    offset: Offset(3, 3),
                                    blurRadius: 9,
                                  )
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          "|",
                          style: TextStyle(
                              color: Color.fromARGB(255, 189, 156, 8),
                              fontSize: 30),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          "Login".toUpperCase(),
                          style: GoogleFonts.manrope(
                            textStyle: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                              fontSize: 20,
                              shadows: [
                                Shadow(
                                  color: Color.fromARGB(255, 189, 156, 8),
                                  offset: Offset(3, 3),
                                  blurRadius: 8,
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Container(
                      padding: EdgeInsets.all(20.0),
                      width: 380,
                      decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(width: 2, color: Colors.white),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                                color: Color.fromARGB(255, 189, 156, 8),
                                offset: Offset(9, 4.5),
                                blurRadius: 4)
                          ]),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              height: 20,
                            ),
                            TextFormField(
                              controller: namecontroller,
                              decoration: InputDecoration(
                                  prefixIcon: Icon(
                                    Icons.person_outlined,
                                    size: 20,
                                    color: Colors.black,
                                  ),
                                  label: Text("Name",
                                      style: GoogleFonts.raleway(
                                        textStyle: TextStyle(
                                            color: Color.fromARGB(
                                                255, 189, 156, 8),
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold),
                                      )),
                                  filled: true, // Enable background color
                                  fillColor: Colors.white,
                                  border: UnderlineInputBorder(
                                    // Correct way to add a border
                                    borderSide: BorderSide(
                                        color:
                                            Color.fromARGB(255, 189, 156, 8)),
                                  ),
                                  enabledBorder: UnderlineInputBorder(
                                    // Correct way to add a border
                                    borderSide: BorderSide(
                                        color:
                                            Color.fromARGB(255, 189, 156, 8)),
                                  ),
                                  focusedBorder: UnderlineInputBorder(
                                    // Correct way to add a border
                                    borderSide: BorderSide(
                                        color:
                                            Color.fromARGB(255, 189, 156, 8)),
                                  ),
                                  errorBorder: UnderlineInputBorder(
                                    // Correct way to add a border
                                    borderSide: BorderSide(
                                        color:
                                            Color.fromARGB(255, 189, 156, 8)),
                                  ),
                                  errorStyle: GoogleFonts.raleway(
                                      color: Colors.red,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold)),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Name is required *";
                                }
                                return null;
                              },
                            ),
                            SizedBox(
                              height: 20,
                            ),
                            TextFormField(
                              controller: usernamecontroller,
                              decoration: InputDecoration(
                                  prefixIcon: Icon(
                                    Icons.person_2_outlined,
                                    size: 20,
                                    color: Colors.black,
                                  ),
                                  label: Text("User Name",
                                      style: GoogleFonts.raleway(
                                        textStyle: TextStyle(
                                            color: Color.fromARGB(
                                                255, 189, 156, 8),
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold),
                                      )),
                                  filled: true, // Enable background color
                                  fillColor: Colors.white,
                                  border: UnderlineInputBorder(
                                    // Correct way to add a border
                                    borderSide: BorderSide(
                                        color:
                                            Color.fromARGB(255, 189, 156, 8)),
                                  ),
                                  enabledBorder: UnderlineInputBorder(
                                    // Correct way to add a border
                                    borderSide: BorderSide(
                                        color:
                                            Color.fromARGB(255, 189, 156, 8)),
                                  ),
                                  focusedBorder: UnderlineInputBorder(
                                    // Correct way to add a border
                                    borderSide: BorderSide(
                                        color:
                                            Color.fromARGB(255, 189, 156, 8)),
                                  ),
                                  errorBorder: UnderlineInputBorder(
                                    // Correct way to add a border
                                    borderSide: BorderSide(
                                        color:
                                            Color.fromARGB(255, 189, 156, 8)),
                                  ),
                                  errorStyle: GoogleFonts.raleway(
                                      color: Colors.red,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold)),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "User Name is required *";
                                }
                                return null;
                              },
                            ),
                            SizedBox(
                              height: 20,
                            ),
                            TextFormField(
                              controller: emailcontrller,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                  prefixIcon: Icon(
                                    Icons.mail_outline_rounded,
                                    size: 20,
                                    color: Colors.black,
                                  ),
                                  label: Text("E-Mail",
                                      style: GoogleFonts.raleway(
                                        textStyle: TextStyle(
                                            color: Color.fromARGB(
                                                255, 189, 156, 8),
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold),
                                      )),
                                  filled: true, // Enable background color
                                  fillColor: Colors.white,
                                  border: UnderlineInputBorder(
                                    // Correct way to add a border
                                    borderSide: BorderSide(
                                        color:
                                            Color.fromARGB(255, 189, 156, 8)),
                                  ),
                                  enabledBorder: UnderlineInputBorder(
                                    // Correct way to add a border
                                    borderSide: BorderSide(
                                        color:
                                            Color.fromARGB(255, 189, 156, 8)),
                                  ),
                                  focusedBorder: UnderlineInputBorder(
                                    // Correct way to add a border
                                    borderSide: BorderSide(
                                        color:
                                            Color.fromARGB(255, 189, 156, 8)),
                                  ),
                                  errorBorder: UnderlineInputBorder(
                                    // Correct way to add a border
                                    borderSide: BorderSide(
                                        color:
                                            Color.fromARGB(255, 189, 156, 8)),
                                  ),
                                  errorText: errormailmeassage,
                                  errorStyle: GoogleFonts.raleway(
                                      color: Colors.red,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold)),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Email is required *";
                                } else if (!RegExp(
                                        r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$")
                                    .hasMatch(value)) {
                                  return "Enter a valid email *";
                                }
                                return null;
                              },
                            ),
                            Row(
                              children: [
                                SizedBox(
                                  height: 25,
                                ),
                                Expanded(
                                  child: TextFormField(
                                    controller: passwordcontroller,
                                    obscureText: _isObscured,
                                    decoration: InputDecoration(
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                              _isObscured
                                                  ? Icons.visibility_off
                                                  : Icons.visibility,
                                              size: 20,
                                              color: Colors.black),
                                          onPressed: () {
                                            setState(() {
                                              _isObscured = !_isObscured;
                                            });
                                          },
                                        ),
                                        label: Text("Password",
                                            style: GoogleFonts.raleway(
                                              textStyle: TextStyle(
                                                  color: Color.fromARGB(
                                                      255, 189, 156, 8),
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold),
                                            )),
                                        filled: true, // Enable background color
                                        fillColor: Colors.white,
                                        errorText: errorpasswordmeassage,
                                        border: UnderlineInputBorder(
                                          // Correct way to add a border
                                          borderSide: BorderSide(
                                              color: Color.fromARGB(
                                                  255, 189, 156, 8)),
                                        ),
                                        enabledBorder: UnderlineInputBorder(
                                          // Correct way to add a border
                                          borderSide: BorderSide(
                                              color: Color.fromARGB(
                                                  255, 189, 156, 8)),
                                        ),
                                        focusedBorder: UnderlineInputBorder(
                                          // Correct way to add a border
                                          borderSide: BorderSide(
                                              color: Color.fromARGB(
                                                  255, 189, 156, 8)),
                                        ),
                                        errorBorder: UnderlineInputBorder(
                                          // Correct way to add a border
                                          borderSide: BorderSide(
                                              color: Color.fromARGB(
                                                  255, 189, 156, 8)),
                                        ),
                                        errorStyle: GoogleFonts.raleway(
                                            color: Colors.red,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold)),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return "Password is required *"; // Check empty input
                                      } else if (value.length < 6) {
                                        return "Password must be 6 characters *"; // Minimum length validation
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                SizedBox(
                                  width: 20,
                                ),
                                Expanded(
                                  child: TextFormField(
                                    controller: conatactcontroller,
                                    decoration: InputDecoration(
                                        prefixIcon: Icon(
                                          Icons.phone_outlined,
                                          size: 20,
                                          color: Colors.black,
                                        ),
                                        label: Text("Contact",
                                            style: GoogleFonts.raleway(
                                              textStyle: TextStyle(
                                                  color: Color.fromARGB(
                                                      255, 189, 156, 8),
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold),
                                            )),
                                        errorText: "",
                                        filled: true, // Enable background color
                                        fillColor: Colors.white,
                                        border: UnderlineInputBorder(
                                          // Correct way to add a border
                                          borderSide: BorderSide(
                                              color: Color.fromARGB(
                                                  255, 189, 156, 8)),
                                        ),
                                        enabledBorder: UnderlineInputBorder(
                                          // Correct way to add a border
                                          borderSide: BorderSide(
                                              color: Color.fromARGB(
                                                  255, 189, 156, 8)),
                                        ),
                                        focusedBorder: UnderlineInputBorder(
                                          // Correct way to add a border
                                          borderSide: BorderSide(
                                              color: Color.fromARGB(
                                                  255, 189, 156, 8)),
                                        ),
                                        errorBorder: UnderlineInputBorder(
                                          // Correct way to add a border
                                          borderSide: BorderSide(
                                              color: Color.fromARGB(
                                                  255, 189, 156, 8)),
                                        ),
                                        errorStyle: GoogleFonts.raleway(
                                            color: Colors.red,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold)),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return "Number is required *";
                                      } else if (RegExp(r"^\d{4}-\d{6}$")

                                          .hasMatch(value)) {
                                        return "Enter a valid Number *";
                                      }
                                      return null;
                                    },
                                  ),
                                )
                              ],
                            ),
                            SizedBox(
                              height: 30,
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                      onTap: () {
                                        print("ok");
                                        Navigator.pushNamed(context, "/login");
                                      },
                                      child: Container(
                                        alignment: Alignment.center,
                                        child: Text("login".toUpperCase(),
                                            style: GoogleFonts.raleway(
                                              textStyle: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold),
                                            )),
                                        decoration: BoxDecoration(
                                            border: Border.all(
                                                width: 5,
                                                color: Color.fromARGB(
                                                    255, 189, 156, 8)),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                            color: Color.fromARGB(
                                                255, 189, 156, 8),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black,
                                                offset: Offset(4, 4),
                                                blurRadius: 9,
                                              )
                                            ]),
                                        width: 300,
                                        height: 40,
                                      )),
                                ),
                                SizedBox(
                                  width: 20,
                                ),
                                Expanded(
                                  child: GestureDetector(
                                      onTap: () {
                                        signup();
                                      },
                                      child: Container(
                                        alignment: Alignment.center,
                                        child: Text("resgister".toUpperCase(),
                                            textWidthBasis:
                                                TextWidthBasis.parent,
                                            style: GoogleFonts.raleway(
                                              textStyle: TextStyle(
                                                  color: Color.fromARGB(
                                                      255, 189, 156, 8),
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold),
                                            )),
                                        decoration: BoxDecoration(
                                            border: Border.all(
                                              width: 5,
                                              color: Colors.black,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                            color: Colors.black,
                                            boxShadow: [
                                              BoxShadow(
                                                color: Color.fromARGB(
                                                    255, 189, 156, 8),
                                                offset: Offset(4, 4),
                                                blurRadius: 9,
                                              )
                                            ]),
                                        width: 300,
                                        height: 40,
                                      )),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ))
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  var emailAddressController = TextEditingController();
  var passwordcontroller = TextEditingController();
  String? Name;
  String? erroremailmessage;
  String? errorpassmessage;
  bool _isObscured = true;
  final _formKey = GlobalKey<FormState>();

  // ✅ Save login state
  Future<void> _saveLoginState(
      String email, String name, String id, String yourcurrency,String userName,String contact) async {
    
    
      final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('email', email);
    await prefs.setString('Name', name);
    await prefs.setString('id', id);
    await prefs.setString('Your_Currency', yourcurrency);
    await prefs.setString('User_Name', userName);
    await prefs.setString('Contact', contact);    
    
  
  
    print("User logged in and data saved.");
  }

  Future<void> _clearLoginState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    await prefs.remove('email');
    await prefs.remove('Name');
    await prefs.remove('id');
    await prefs.remove('Your_Currency');
    await prefs.remove('User_Name');
    await prefs.remove('Contact');
    print("user unset");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Just for visibility
      body: Center(
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.all(10.0),
              // Keeps Row at the top
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          "Signup".toUpperCase(),
                          style: GoogleFonts.manrope(
                            textStyle: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                              fontSize: 20,
                              shadows: [
                                Shadow(
                                  color: Color.fromARGB(255, 189, 156, 8),
                                  offset: Offset(3, 3),
                                  blurRadius: 8,
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          "|",
                          style: TextStyle(
                              color: Color.fromARGB(255, 189, 156, 8),
                              fontSize: 30),
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                                width: 2,
                                color: Color.fromARGB(255, 189, 156, 8)),
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 5),
                          child: Text(
                            "Login".toUpperCase(),
                            style: GoogleFonts.manrope(
                              textStyle: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                                fontSize: 20,
                                shadows: [
                                  Shadow(
                                    color: Color.fromARGB(255, 189, 156, 8),
                                    offset: Offset(3, 3),
                                    blurRadius: 9,
                                  )
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Container(
                      padding: EdgeInsets.all(20.0),
                      width: 350,
                      decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(width: 2, color: Colors.white),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                                color: Color.fromARGB(255, 189, 156, 8),
                                offset: Offset(9, 4.5),
                                blurRadius: 4)
                          ]),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              height: 20,
                            ),
                            TextFormField(
                              controller: emailAddressController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                  prefixIcon: Icon(
                                    Icons.mail_outline_rounded,
                                    size: 20,
                                    color: Colors.black,
                                  ),
                                  label: Text("E-Mail",
                                      style: GoogleFonts.raleway(
                                        textStyle: TextStyle(
                                            color: Color.fromARGB(
                                                255, 189, 156, 8),
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold),
                                      )),
                                  filled: true, // Enable background color
                                  fillColor: Colors.white,
                                  errorText: errorpassmessage,
                                  border: UnderlineInputBorder(
                                    // Correct way to add a border
                                    borderSide: BorderSide(
                                        color:
                                            Color.fromARGB(255, 189, 156, 8)),
                                  ),
                                  enabledBorder: UnderlineInputBorder(
                                    // Correct way to add a border
                                    borderSide: BorderSide(
                                        color:
                                            Color.fromARGB(255, 189, 156, 8)),
                                  ),
                                  focusedBorder: UnderlineInputBorder(
                                    // Correct way to add a border
                                    borderSide: BorderSide(
                                        color:
                                            Color.fromARGB(255, 189, 156, 8)),
                                  ),
                                  errorBorder: UnderlineInputBorder(
                                    // Correct way to add a border
                                    borderSide: BorderSide(
                                        color:
                                            Color.fromARGB(255, 189, 156, 8)),
                                  ),
                                  errorStyle: GoogleFonts.raleway(
                                      color: Colors.red,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold)),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Email is required *";
                                } else if (!RegExp(
                                        r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$")
                                    .hasMatch(value)) {
                                  return "Enter a valid email *";
                                }
                                return null;
                              },
                            ),
                            SizedBox(
                              height: 20,
                            ),
                            TextFormField(
                              controller: passwordcontroller,
                              keyboardType: TextInputType.visiblePassword,
                              obscureText: _isObscured,
                              decoration: InputDecoration(
                                  prefixIcon: Icon(
                                    Icons.key_outlined,
                                    size: 20,
                                    color: Colors.black,
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                        _isObscured
                                            ? Icons.visibility_off
                                            : Icons.visibility,
                                        size: 20,
                                        color: Colors.black),
                                    onPressed: () {
                                      setState(() {
                                        _isObscured = !_isObscured;
                                      });
                                    },
                                  ),
                                  label: Text("Password",
                                      style: GoogleFonts.raleway(
                                        textStyle: TextStyle(
                                            color: Color.fromARGB(
                                                255, 189, 156, 8),
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold),
                                      )),
                                  filled: true, // Enable background color
                                  fillColor: Colors.white,
                                  errorText: errorpassmessage,
                                  border: UnderlineInputBorder(
                                    // Correct way to add a border
                                    borderSide: BorderSide(
                                        color:
                                            Color.fromARGB(255, 189, 156, 8)),
                                  ),
                                  enabledBorder: UnderlineInputBorder(
                                    // Correct way to add a border
                                    borderSide: BorderSide(
                                        color:
                                            Color.fromARGB(255, 189, 156, 8)),
                                  ),
                                  focusedBorder: UnderlineInputBorder(
                                    // Correct way to add a border
                                    borderSide: BorderSide(
                                        color:
                                            Color.fromARGB(255, 189, 156, 8)),
                                  ),
                                  errorBorder: UnderlineInputBorder(
                                    // Correct way to add a border
                                    borderSide: BorderSide(
                                        color:
                                            Color.fromARGB(255, 189, 156, 8)),
                                  ),
                                  errorStyle: GoogleFonts.raleway(
                                      color: Colors.red,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold)),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Password is required *";
                                }
                                return null;
                              },
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            Container(
                                alignment: Alignment.topLeft,
                                padding: EdgeInsets.all(10.0),
                                child: TextButton(
                                    onPressed: () {
                                      print("Ok");
                                    },
                                    child: Text("Frogot Password..?",
                                        style: GoogleFonts.raleway(
                                          textStyle: TextStyle(
                                              color: Colors.black,
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold),
                                        )))),
                            SizedBox(
                              height: 10,
                            ),
                            Row(
                              children: [
                                SizedBox(
                                  height: 30,
                                ),
                                Expanded(
                                  child: GestureDetector(
                                      onTap: () {
                                        Navigator.pushNamed(context, "/signup");
                                        print("ok");
                                      },
                                      child: Container(
                                        alignment: Alignment.center,
                                        child: Text("register".toUpperCase(),
                                            style: GoogleFonts.raleway(
                                              textStyle: TextStyle(
                                                  color: Color.fromARGB(
                                                      255, 189, 156, 8),
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold),
                                            )),
                                        decoration: BoxDecoration(
                                            border: Border.all(
                                              width: 5,
                                              color: Colors.black,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                            color: Colors.black,
                                            boxShadow: [
                                              BoxShadow(
                                                color: Color.fromARGB(
                                                    255, 189, 156, 8),
                                                offset: Offset(4, 4),
                                                blurRadius: 9,
                                              )
                                            ]),
                                        width: 300,
                                        height: 40,
                                      )),
                                ),
                                SizedBox(
                                  width: 20,
                                ),
                                Expanded(
                                  child: GestureDetector(
                                      onTap: () async {
                                        if (_formKey.currentState!.validate()) {
                                          try {
                                            // Sign in user
                                            final credential =
                                                await FirebaseAuth.instance
                                                    .signInWithEmailAndPassword(
                                              email:
                                                  emailAddressController.text,
                                              password: passwordcontroller.text,
                                            );

                                            // Get the logged-in user
                                            var user = credential.user;
                                            if (user != null) {
                                              // Fetch user data from Firestore
                                              var userData =
                                                  await FirebaseFirestore
                                                      .instance
                                                      .collection('Users')
                                                      .where('id',
                                                          isEqualTo: user.uid)
                                                      .get();

                                              String Name = userData.docs.first
                                                      .data()?['Name'] ??
                                                  "Guest";
                                              String userid = userData
                                                      .docs.first
                                                      .data()?['id'] ??
                                                  "Guest";
                                              String Your_Currency =
                                                  userData.docs.first.data()?[
                                                          'Your_Currency'] ??
                                                      "USD";
                                              String username = userData
                                                      .docs.first
                                                      .data()?['User_Name'] ??
                                                  "Guest";
                                                   String phone = userData
                                                      .docs.first
                                                      .data()?['Contact'].toString() ??
                                                  "Guest";
                                                  

                                            
                                              // Show success message
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                    content: Text(
                                                        "Signed in as ${emailAddressController.text}")),
                                              );
                                              print(Name);

  await _saveLoginState(
                                                
                                                  emailAddressController.text,
                                                  Name,
                                                  userid,
                                                  Your_Currency,
                                                  username,
                                                  phone
                                                  
                                                  );

                                              // Save login state
                                              

                                              // Navigate to Home Screen
                                              setState(() {
                                                 Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) => Home(
                                                    email:
                                                        emailAddressController
                                                            .text,
                                                    name: Name,
                                                    yourcurrency: Your_Currency,username: username,
                                                  ),
                                                ),
                                              );
                                              });
                                             
                                            }
                                          } on FirebaseAuthException catch (e) {
                                            print(e);
                                            await _clearLoginState();
                                            setState(() {
                                              if (e.code == 'user-not-found') {
                                                erroremailmessage =
                                                    "No User Found *";
                                              } else if (e.code ==
                                                  'wrong-password') {
                                                errorpassmessage =
                                                    "Incorrect Password *";
                                              } else if (e.code ==
                                                  'invalid-credential') {
                                                errorpassmessage =
                                                    "Invalid Credentials";
                                              }
                                            });
                                          }
                                        }
                                      },
                                      child: Container(
                                        alignment: Alignment.center,
                                        child: Text("login".toUpperCase(),
                                            style: GoogleFonts.raleway(
                                              textStyle: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold),
                                            )),
                                        decoration: BoxDecoration(
                                            border: Border.all(
                                                width: 5,
                                                color: Color.fromARGB(
                                                    255, 189, 156, 8)),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                            color: Color.fromARGB(
                                                255, 189, 156, 8),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black,
                                                offset: Offset(4, 4),
                                                blurRadius: 9,
                                              )
                                            ]),
                                        width: 300,
                                        height: 40,
                                      )),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ))
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
