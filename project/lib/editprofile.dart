import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:http/http.dart' as http;
import 'package:project/Signup.dart';
import 'package:project/feedback.dart';
import 'package:project/search.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EditProfile extends StatefulWidget {
  final String? email;
  final String? name;
  final String? id;
  final String? yourcurrency;
  final String? username;
  final String? contact;

  const EditProfile(
      {Key? key,
      this.email,
      this.name,
      this.id,
      this.yourcurrency,
      this.username,
      this.contact})
      : super(key: key);
  @override
  State<EditProfile> createState() => _EditProfileState();
}

final _formKey = GlobalKey<FormState>();

class _EditProfileState extends State<EditProfile> {
// search
  void search() {
    TextEditingController searchcontroller = TextEditingController();

    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: Colors.white,
            title: Text(
              "Search".toUpperCase(),
              style: GoogleFonts.exo(
                textStyle: TextStyle(
                  color: Color.fromARGB(255, 189, 156, 8),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                  fontSize: 25,
                ),
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Expanded(
                      // Set width to avoid overflow
                      child: TextFormField(
                        controller: searchcontroller,
                        decoration: InputDecoration(
                          fillColor: Colors.white,
                          filled: true,
                          prefixIcon: Icon(
                            Icons.search_outlined,
                            size: 20,
                            color: Colors.black,
                          ),
                          label: Text("Search",
                              style: GoogleFonts.raleway(
                                textStyle: TextStyle(
                                    color: Colors.black,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold),
                              )),
                          border: OutlineInputBorder(
                            // Correct way to add a border
                            borderSide: BorderSide(color: Colors.black),
                          ),
                          enabledBorder: OutlineInputBorder(
                            // Correct way to add a border
                            borderSide: BorderSide(color: Colors.black),
                          ),
                          focusedBorder: OutlineInputBorder(
                            // Correct way to add a border
                            borderSide: BorderSide(color: Colors.black),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  // Handle cancel action
                  Navigator.of(context).pop(context);
                },
                child: Text('Cancel'),
              ),
              GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Search(
                          query: searchcontroller.text,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    alignment: Alignment.center,
                    child: Text("Click".toUpperCase(),
                        style: GoogleFonts.raleway(
                          textStyle: TextStyle(
                              color: Colors.black,
                              fontSize: 15,
                              fontWeight: FontWeight.bold),
                        )),
                    decoration: BoxDecoration(
                        border: Border.all(
                            width: 5, color: Color.fromARGB(255, 189, 156, 8)),
                        borderRadius: BorderRadius.circular(20),
                        color: Color.fromARGB(255, 189, 156, 8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black,
                            offset: Offset(5, 5),
                            blurRadius: 9,
                          )
                        ]),
                    width: 100,
                    height: 40,
                  )),
            ],
          );
        });
  }
  void Editconatact() async {
    // Fetch Firestore Data
    var collectionRef = FirebaseFirestore.instance.collection('Users');
    var snapshot = await collectionRef.where('id', isEqualTo: widget.id).get();

    // Check if user exists
    if (snapshot.docs.isNotEmpty) {
      TextEditingController contactController =
          TextEditingController(text: widget.contact ?? "");

      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: Colors.white,
            title: Text(
              "Edit Your Number".toUpperCase(),
              style: GoogleFonts.raleway(
                textStyle: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                  fontSize: 16,
                ),
              ),
            ),
            content: Form(
              key: _formKey,
              child: TextFormField(
                controller: contactController,
                decoration: InputDecoration(
                  label: Text(
                    "Number",
                    style: GoogleFonts.raleway(
                      textStyle: TextStyle(
                        color: Colors.black,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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
                                      } else if (!RegExp(r"^\d{4} \d{7}$")
                                          .hasMatch(value)) {
                                        return "Enter a valid Number *";
                                      }
                                      return null;
                                    },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('Cancel'),
              ),
              GestureDetector(
                onTap: () async {
                  if (_formKey.currentState!.validate()) {
                    var docId = snapshot.docs.first.id;
                    await collectionRef.doc(docId).update({
                      'Contact': contactController.text,
                    });
ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text("Conatct Edited Form ${contactController.text}..!"),
                        ));
                    Navigator.pushNamed(context, '/editprofile');
                  }
                },
                child: Container(
                  alignment: Alignment.center,
                  child: Text(
                    "Update".toUpperCase(),
                    style: GoogleFonts.raleway(
                      textStyle: TextStyle(
                        color: Colors.black,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                        width: 5, color: Color.fromARGB(255, 189, 156, 8)),
                    borderRadius: BorderRadius.circular(20),
                    color: Color.fromARGB(255, 189, 156, 8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black,
                        offset: Offset(5, 5),
                        blurRadius: 9,
                      )
                    ],
                  ),
                  width: 100,
                  height: 40,
                ),
              ),
            ],
          );
        },
      );
    }
  }
  void EditName() async {
    // Fetch Firestore Data
    var collectionRef = FirebaseFirestore.instance.collection('Users');
    var snapshot = await collectionRef.where('id', isEqualTo: widget.id).get();

    // Check if user exists
    if (snapshot.docs.isNotEmpty) {
      TextEditingController editController =
          TextEditingController(text: widget.name ?? "");

      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: Colors.white,
            title: Text(
              "Edit Your Name".toUpperCase(),
              style: GoogleFonts.raleway(
                textStyle: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                  fontSize: 16,
                ),
              ),
            ),
            content: Form(
              key: _formKey,
              child: TextFormField(
                controller: editController,
                decoration: InputDecoration(
                  label: Text(
                    "Name",
                    style: GoogleFonts.raleway(
                      textStyle: TextStyle(
                        color: Colors.black,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Name is required *";
                  }
                  return null;
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('Cancel'),
              ),
              GestureDetector(
                onTap: () async {
                  if (_formKey.currentState!.validate()) {
                    var docId = snapshot.docs.first.id;
                    await collectionRef.doc(docId).update({
                      'Name': editController.text,
                    });
ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text("Name Edited Form ${editController.text}..!"),
                        ));
                    Navigator.pushNamed(context, '/editprofile');
                  }
                },
                child: Container(
                  alignment: Alignment.center,
                  child: Text(
                    "Update".toUpperCase(),
                    style: GoogleFonts.raleway(
                      textStyle: TextStyle(
                        color: Colors.black,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                        width: 5, color: Color.fromARGB(255, 189, 156, 8)),
                    borderRadius: BorderRadius.circular(20),
                    color: Color.fromARGB(255, 189, 156, 8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black,
                        offset: Offset(5, 5),
                        blurRadius: 9,
                      )
                    ],
                  ),
                  width: 100,
                  height: 40,
                ),
              ),
            ],
          );
        },
      );
    }
  }

  void EditUserName() async {
    // Fetch Firestore Data
    var collectionRef = FirebaseFirestore.instance.collection('Users');
    var snapshot = await collectionRef.where('id', isEqualTo: widget.id).get();

    // Check if user exists
    if (snapshot.docs.isNotEmpty) {
      TextEditingController edituserController =
          TextEditingController(text: widget.username ?? "");

      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: Colors.white,
            title: Text(
              "Edit Your User Name".toUpperCase(),
              style: GoogleFonts.raleway(
                textStyle: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                  fontSize: 16,
                ),
              ),
            ),
            content: Form(
              key: _formKey,
              child: TextFormField(
                controller: edituserController,
                decoration: InputDecoration(
                  label: Text(
                    "User Name",
                    style: GoogleFonts.raleway(
                      textStyle: TextStyle(
                        color: Colors.black,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "User Name is required *";
                  }
                  return null;
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('Cancel'),
              ),
              GestureDetector(
                onTap: () async {
                  if (_formKey.currentState!.validate()) {
                    var docId = snapshot.docs.first.id;
                    await collectionRef.doc(docId).update({
                      'User_Name': edituserController.text,
                    });
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text("User Name Edited Form ${edituserController.text}..!"),
                        ));

                    Navigator.pushNamed(context, '/editprofile');
                  }
                },
                child: Container(
                  alignment: Alignment.center,
                  child: Text(
                    "Update".toUpperCase(),
                    style: GoogleFonts.raleway(
                      textStyle: TextStyle(
                        color: Colors.black,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                        width: 5, color: Color.fromARGB(255, 189, 156, 8)),
                    borderRadius: BorderRadius.circular(20),
                    color: Color.fromARGB(255, 189, 156, 8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black,
                        offset: Offset(5, 5),
                        blurRadius: 9,
                      )
                    ],
                  ),
                  width: 100,
                  height: 40,
                ),
              ),
            ],
          );
        },
      );
    }
  }

  void Editcurrency() async {
    // Fetch Firestore Data
    var collectionRef = FirebaseFirestore.instance.collection('Users');
    var snapshot = await collectionRef.where('id', isEqualTo: widget.id).get();

    // Check if user exists
    if (snapshot.docs.isNotEmpty) {
      late String _selectedFromCurrency = widget.yourcurrency ?? "PKR";
      final List<String> _currencies = [
        "USD",
        "AED",
        "AFN",
        "ALL",
        "AMD",
        "ANG",
        "AOA",
        "ARS",
        "AUD",
        "AWG",
        "AZN",
        "BAM",
        "BBD",
        "BDT"
            "BGN",
        "BHD",
        "BIF",
        "BMD",
        "BND",
        "BOB",
        "BRL",
        "BSD",
        "BTN",
        "BWP",
        "BYN",
        "BZD",
        "CAD",
        "CDF",
        "CHF",
        "CLP",
        "CNY",
        "COP",
        "CRC",
        "CUP",
        "CVE",
        "CZK",
        "DJF",
        "DKK",
        "DOP",
        "DZD",
        "EGP",
        "ERN",
        "ETB",
        "EUR",
        "FJD",
        "FKP",
        "FOK",
        "GBP",
        "GEL",
        "GGP",
        "GHS",
        "GIP",
        "GMD",
        "GNF",
        "GTQ",
        "GYD",
        "HKD",
        "HNL",
        "HRK",
        "HTG",
        "HUF",
        "IDR",
        "ILS",
        "IMP",
        "INR",
        "IQD",
        "IRR",
        "ISK",
        "JEP",
        "JMD",
        "JOD",
        "JPY",
        "KES",
        "KGS",
        "KHR",
        "KID",
        "KMF",
        "KRW",
        "KWD",
        "KYD",
        "KZT",
        "LAK",
        "LBP",
        "LKR",
        "LRD",
        "LSL",
        "LYD",
        "MAD",
        "MDL",
        "MGA",
        "MKD",
        "MMK",
        "MNT",
        "MOP",
        "MRU",
        "MUR",
        "MVR",
        "MWK",
        "MXN",
        "MYR",
        "MZN",
        "NAD",
        "NGN",
        "NIO",
        "NOK",
        "NPR",
        "NZD",
        "OMR",
        "PAB",
        "PEN",
        "PGK",
        "PHP",
        "PKR",
        "PLN",
        "PYG",
        "QAR",
        "RON",
        "RSD",
        "RUB",
        "RWF",
        "SAR",
        "SBD",
        "SCR",
        "SDG",
        "SEK",
        "SGD",
        "SHP",
        "SLE",
        "SLL",
        "SOS",
        "SRD",
        "SSP",
        "STN",
        "SYP",
        "SZL",
        "THB",
        "TJS",
        "TMT",
        "TND",
        "TOP",
        "TRY",
        "TTD",
        "TVD",
        "TWD",
        "TZS",
        "UAH",
        "UGX",
        "UYU",
        "UZS",
        "VES",
        "VND",
        "VUV",
        "WST",
        "XAF",
        "XCD",
        "XDR",
        "XOF",
        "XPF",
        "YER",
        "ZAR",
        "ZMW",
        "ZWL"
      ];
      bool _isLoading = false;
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: Colors.white,
            title: Text(
              "Edit Your Currency".toUpperCase(),
              style: GoogleFonts.raleway(
                textStyle: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                  fontSize: 16,
                ),
              ),
            ),
            content: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedFromCurrency,
                items: _currencies.map((currency) {
                  return DropdownMenuItem(
                    value: currency,
                    child: Text(
                      currency,
                      style: GoogleFonts.raleway(
                        textStyle: TextStyle(
                          color: Colors.black, // Dropdown text color
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedFromCurrency = value!;
                  });

                  // Allow state to update
                  // Save to Firebase
                },

                icon: Icon(Icons.arrow_drop_down,
                    color: Colors.black), // Custom dropdown icon
                dropdownColor:
                    Colors.white, // Background color of dropdown options
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('Cancel'),
              ),
              GestureDetector(
                onTap: () async {
                  var docId = snapshot.docs.first.id;
                  await collectionRef.doc(docId).update({
                    'Your_Currency': _selectedFromCurrency,
                  });
                   ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text("Currency Edited Form ${_selectedFromCurrency}..!"),
                        ));

                  Navigator.pushNamed(context, '/editprofile');
                },
                child: Container(
                  alignment: Alignment.center,
                  child: Text(
                    "Update".toUpperCase(),
                    style: GoogleFonts.raleway(
                      textStyle: TextStyle(
                        color: Colors.black,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                        width: 5, color: Color.fromARGB(255, 189, 156, 8)),
                    borderRadius: BorderRadius.circular(20),
                    color: Color.fromARGB(255, 189, 156, 8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black,
                        offset: Offset(5, 5),
                        blurRadius: 9,
                      )
                    ],
                  ),
                  width: 100,
                  height: 40,
                ),
              ),
            ],
          );
        },
      );
    }
  }

  void Logout() {
    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: Colors.white,
            title: Text(
              "Are You Sure".toUpperCase(),
              style: GoogleFonts.exo(
                textStyle: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                  fontSize: 20,
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  // Handle cancel action
                  Navigator.of(context).pop(context);
                },
                child: Text('Cancel'),
              ),
              GestureDetector(
                 onTap: () async {
                    await FirebaseAuth.instance.signOut();
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setBool('isLoggedIn', false);
                    await prefs.remove('E-Mail');
                    await prefs.remove('Name');
                    await prefs.remove('id');
                    await prefs.remove('Contact');
                    await prefs.remove('User_Name');
                    await prefs.remove('Your_Currency');
                    print("user logged out");
                    Navigator.pushReplacement(context,
                        MaterialPageRoute(builder: (context) => Login()));
                  },
                  child: Container(
                    alignment: Alignment.center,
                    child: Text("Logout".toUpperCase(),
                        style: GoogleFonts.raleway(
                          textStyle: TextStyle(
                              color: Colors.black,
                              fontSize: 15,
                              fontWeight: FontWeight.bold),
                        )),
                    decoration: BoxDecoration(
                        border: Border.all(width: 5, color: Colors.red),
                        borderRadius: BorderRadius.circular(20),
                        color: Colors.red,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black,
                            offset: Offset(5, 5),
                            blurRadius: 9,
                          )
                        ]),
                    width: 100,
                    height: 40,
                  )),
            ],
          );
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color.fromARGB(255, 189, 156, 8),
                  Color.fromARGB(255, 111, 92, 4)
                ], // ✅ Gradient Background
              ),
            ),
          ),
          elevation: 10,
          title: Row(
            children: [
              Text(
                "CureenSee".toUpperCase(),
                style: GoogleFonts.orbitron(
                  textStyle: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                    fontSize: 20,
                    shadows: [
                      Shadow(
                        color: Color.fromARGB(255, 111, 92, 4),
                        offset: Offset(3, 3),
                        blurRadius: 5,
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: () {
                search();
              },
              icon: Icon(Icons.search_rounded,
                  color: Color.fromARGB(255, 189, 156, 8)),
            ),
            Row(
              children: [
                Icon(
                  Icons.circle,
                  color: Color.fromARGB(255, 189, 156, 8),
                  size: 10,
                ),
                SizedBox(
                  width: 5,
                ),
                Text(widget.yourcurrency ?? "PKR",
                    style: GoogleFonts.exo(
                      textStyle: TextStyle(
                          color: Colors.black,
                          fontSize: 15,
                          fontWeight: FontWeight.bold),
                    )),
                SizedBox(
                  width: 15,
                ),
              ],
            )
          ],
        ),
        drawer: Drawer(
          backgroundColor: Colors.black, // Drawer background color
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drawer Header with a Background
              DrawerHeader(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color.fromARGB(255, 189, 156, 8),
                      Color.fromARGB(255, 111, 92, 4)
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "CureenSee".toUpperCase(),
                        style: GoogleFonts.orbitron(
                          textStyle: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                            fontSize: 30,
                            shadows: [
                              Shadow(
                                color: Color.fromARGB(255, 111, 92, 4),
                                offset: Offset(4, 4),
                                blurRadius: 5,
                              )
                            ],
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.person_outlined,
                            color: Colors.black,
                            size: 30,
                            shadows: [
                              Shadow(
                                color: Color.fromARGB(255, 111, 92, 4),
                                offset: Offset(4, 4),
                                blurRadius: 5,
                              )
                            ],
                          ),
                          SizedBox(width: 10),
                          Text(
                            "Hi, ${widget.name?.split(' ').first ?? ''}"
                                .toUpperCase(),
                            style: GoogleFonts.orbitron(
                              textStyle: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                                fontSize: 20,
                                shadows: [
                                  Shadow(
                                    color: Color.fromARGB(255, 111, 92, 4),
                                    offset: Offset(4, 4),
                                    blurRadius: 5,
                                  )
                                ],
                              ),
                            ),
                          )
                        ],
                      )
                    ]),
              ),

              // Drawer Items
              ListTile(
                leading: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(
                    Icons.history_rounded,
                    color: Color.fromARGB(255, 189, 156, 8),
                    size: 20,
                  ),
                  TextButton(
                      onPressed: () {
                        Navigator.pushNamed(context, '/save');
                      },
                      child: Text(
                        "History".toUpperCase(),
                        style: GoogleFonts.exo(
                          textStyle: TextStyle(
                            color: Colors.white,
                            letterSpacing: 1,
                            fontSize: 15,
                          ),
                        ),
                      )),
                ]),
                onTap: () => Navigator.pop(context),
              ),
              Divider(),

              ListTile(
                leading: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(
                    Icons.thumb_up_alt_outlined,
                    color: Color.fromARGB(255, 189, 156, 8),
                    size: 20,
                  ),
                  TextButton(
                      onPressed: () {
                        Navigator.pushNamed(context, '/like');
                      },
                      child: Text(
                        "LIKED".toUpperCase(),
                        style: GoogleFonts.exo(
                          textStyle: TextStyle(
                            color: Colors.white,
                            letterSpacing: 1,
                            fontSize: 15,
                          ),
                        ),
                      )),
                ]),
                onTap: () => Navigator.pop(context),
              ),
              Divider(),

              ListTile(
                leading: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(
                    Icons.account_box_outlined,
                    color: Color.fromARGB(255, 189, 156, 8),
                    size: 20,
                  ),
                  TextButton(
                      onPressed: () {
                        Navigator.pushNamed(context, '/profile');
                      },
                      child: Text(
                        "Profile".toUpperCase(),
                        style: GoogleFonts.exo(
                          textStyle: TextStyle(
                            color: Colors.white,
                            letterSpacing: 1,
                            fontSize: 15,
                          ),
                        ),
                      )),
                ]),
                onTap: () => Navigator.pop(context),
              ),
              Divider(),

            ListTile(
              leading: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(
                  Icons.notifications_outlined,
                  color: Color.fromARGB(255, 189, 156, 8),
                  size: 20,
                ),
                TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/notifiaction');
                    },
                    child: Text(
                      "Notifiaction".toUpperCase(),
                      style: GoogleFonts.exo(
                        textStyle: TextStyle(
                          color: Colors.white,
                          letterSpacing: 1,
                          fontSize: 15,
                        ),
                      ),
                    )),
              ]),
              onTap: () => Navigator.pop(context),
            ),
              Divider(),
              ListTile(
                leading: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(
                    Icons.logout_outlined,
                    color: Color.fromARGB(255, 189, 156, 8),
                    size: 20,
                  ),
                  TextButton(
                      onPressed: () {
                        Logout();
                      },
                      child: Text(
                        "Logout".toUpperCase(),
                        style: GoogleFonts.exo(
                          textStyle: TextStyle(
                            color: Colors.white,
                            letterSpacing: 1,
                            fontSize: 15,
                          ),
                        ),
                      )),
                ]),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
        bottomNavigationBar: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            // Background Container with Gradient

            Container(
              height: 65,
              decoration: BoxDecoration(
                color: Color.fromARGB(255, 189, 156, 8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 10,
                    offset: Offset(0, -3),
                  ),
                ],
              ),
            ),

            // Bottom Navigation Bar
            BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.transparent,
              showSelectedLabels: false,
              showUnselectedLabels: false,
              items: [
                BottomNavigationBarItem(
                  icon: Align(
                    alignment: Alignment.center,
                    child: InkWell(
                      onTap: () => Navigator.pushNamed(context, '/'),
                      child: Icon(Icons.home_outlined,
                          size: 28, color: Colors.black),
                    ),
                  ),
                  label: '',
                ),
                BottomNavigationBarItem(
                  icon: Align(
                    alignment: Alignment.center,
                    child: InkWell(
                      onTap: () => Navigator.pushNamed(context, '/currencies'),
                      child: Icon(Icons.currency_exchange_outlined,
                          size: 28, color: Colors.black),
                    ),
                  ),
                  label: '',
                ),
                BottomNavigationBarItem(
                  icon: Align(
                    alignment: Alignment.center,
                    child: InkWell(
                      onTap: () => Navigator.pushNamed(context, '/trend'),
                      child: Icon(Icons.trending_up_outlined,
                          size: 28, color: Colors.black),
                    ),
                  ),
                  label: '',
                ),
                BottomNavigationBarItem(
                  icon: Align(
                    alignment: Alignment.center,
                    child: InkWell(
                      onTap: () => Navigator.pushNamed(context, '/feedback'),
                      child: Icon(Icons.feedback_outlined,
                          size: 28, color: Colors.black),
                    ),
                  ),
                  label: '',
                ),
                BottomNavigationBarItem(
                  icon: Align(
                    alignment: Alignment.center,
                    child: InkWell(
                      onTap: () => Navigator.pushNamed(context, '/faqs'),
                      child: Icon(Icons.question_answer_outlined,
                          size: 28, color: Colors.black),
                    ),
                  ),
                  label: '',
                ),
                BottomNavigationBarItem(
                  icon: Align(
                    alignment: Alignment.center,
                    child: InkWell(
                      onTap: () => Navigator.pushNamed(context, '/contact'),
                      child: Icon(Icons.phone_outlined,
                          size: 28, color: Colors.black),
                    ),
                  ),
                  label: '',
                ),
              ],
            ),
          ],
        ),
        body: ListView(children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: 20,
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Edit Profile".toUpperCase(),
                      style: GoogleFonts.exo(
                        textStyle: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                          fontSize: 30,
                          shadows: [
                            Shadow(
                              color: Color.fromARGB(255, 111, 92, 4),
                              offset: Offset(3, 3),
                              blurRadius: 9,
                            )
                          ],
                        ),
                      ),
                    ),
                    Text(
                      "~~${widget.name?.split(' ').last ?? ''} Edit Your profile"
                          .toUpperCase(),
                      style: GoogleFonts.raleway(
                        textStyle: TextStyle(
                            color: Color.fromARGB(255, 189, 156, 8),
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                            fontSize: 10,
                            fontStyle: FontStyle.italic),
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 10,
                ),
                Container(
                    width: 300,
                    child: Column(
                      children: [
                        Column(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                  color: Color.fromARGB(255, 189, 156, 8),
                                  borderRadius: BorderRadius.circular(50)),
                              child: Image.asset(
                                'assets/images/profile.png',
                                width: 100, // Set width
                                height: 100, // Set height
                                fit: BoxFit.cover, // Adjust how the image fits
                              ),
                            )
                          ],
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Divider(),
                            Container(
                              height: 50,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 10,
                                  ),
                                  Text(
                                    "Name : ",
                                    style: GoogleFonts.manrope(
                                      textStyle: TextStyle(
                                        color: Color.fromARGB(255, 189, 156, 8),
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    widget.name ?? "Guest",
                                    style: GoogleFonts.manrope(
                                      textStyle: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      EditName();
                                    },
                                    icon: Icon(
                                      Icons.edit,
                                      color: Colors.green,
                                    ),
                                  )
                                ],
                              ),
                            ),
                            Divider(),
                            Container(
                                height: 50,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      width: 10,
                                    ),
                                    Text(
                                      "User Name : ",
                                      style: GoogleFonts.manrope(
                                        textStyle: TextStyle(
                                          color:
                                              Color.fromARGB(255, 189, 156, 8),
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      widget.username ?? "Guest",
                                      style: GoogleFonts.manrope(
                                        textStyle: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () {
                                        EditUserName();
                                      },
                                      icon: Icon(
                                        Icons.edit,
                                        color: Colors.green,
                                      ),
                                    )
                                  ],
                                )),
                            Divider(),
                            Container(
                              height: 50,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 10,
                                  ),
                                  Text(
                                    "E-Mail : ",
                                    style: GoogleFonts.manrope(
                                      textStyle: TextStyle(
                                        color: Color.fromARGB(255, 189, 156, 8),
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    widget.email ?? "Guest",
                                    style: GoogleFonts.manrope(
                                      textStyle: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Divider(),
                            Container(
                              height: 50,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 10,
                                  ),
                                  Text(
                                    "Number : ",
                                    style: GoogleFonts.manrope(
                                      textStyle: TextStyle(
                                        color: Color.fromARGB(255, 189, 156, 8),
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    widget.contact ?? "00",
                                    style: GoogleFonts.manrope(
                                      textStyle: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      Editconatact();
                                    },
                                    icon: Icon(
                                      Icons.edit,
                                      color: Colors.green,
                                    ),
                                  )
                                ],
                              ),
                            ),
                            Divider(),
                            Container(
                              height: 50,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 10,
                                  ),
                                  Text(
                                    "Your Currency : ",
                                    style: GoogleFonts.manrope(
                                      textStyle: TextStyle(
                                        color: Color.fromARGB(255, 189, 156, 8),
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    widget.yourcurrency ?? "PKR",
                                    style: GoogleFonts.manrope(
                                      textStyle: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      Editcurrency();
                                    },
                                    icon: Icon(
                                      Icons.edit,
                                      color: Colors.green,
                                    ),
                                  )
                                ],
                              ),
                            ),
                            Divider(),
                            TextButton(
                                onPressed: () {
                                  Navigator.pushNamed(context, '/currencies');
                                },
                                child: Container(
                                  alignment: Alignment.center,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.edit_sharp,
                                        color: Colors.black,
                                        size: 25,
                                      ),
                                      Text("Edit Profile".toUpperCase(),
                                          style: GoogleFonts.raleway(
                                            textStyle: TextStyle(
                                                color: Colors.black,
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold),
                                          )),
                                    ],
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    gradient: LinearGradient(colors: [
                                      Color.fromARGB(255, 111, 92, 4),
                                      Colors.white,
                                    ]),
                                  ),
                                  width: 150,
                                  height: 40,
                                )),
                          ],
                        ),
                      ],
                    ))
              ],
            ),
          )
        ]));
  }
}
