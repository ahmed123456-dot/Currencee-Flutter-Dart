import 'dart:collection';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:project/Signup.dart';
import 'package:project/search.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Liked extends StatefulWidget {
  final String? email;

  final String? name;
  final String? id;
  final String? yourcurrency;
  const Liked({Key? key, this.email, this.name, this.id, this.yourcurrency})
      : super(key: key);

  @override
  State<Liked> createState() => _LikedState();
}

class _LikedState extends State<Liked> {
  TextEditingController searchController = TextEditingController();

  late String _selectedFromCurrency2 = widget.yourcurrency ?? "USD";

  int _currentPage = 0; // Track current page
  final int _itemsPerPage = 4; // Show 10 currencies per page

  getdata() async {
    var respnse = await http.get(Uri.parse(
        'https://v6.exchangerate-api.com/v6/8b479349a6ea485cfb9018d5/latest/$_selectedFromCurrency2'));
    var data = jsonDecode(respnse.body);
    return data;
  }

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
  Map<String, int> likedCurrencies = {};
  Map<String, int> saveCurrencies = {};

  void toggleLikeStatus(String currency) async {
    var collectionRef = FirebaseFirestore.instance.collection('Liked');

    var snapshot =
        await collectionRef.where('currency', isEqualTo: currency)
        .where('User_Id', isEqualTo: widget.id) // Filter by user
        .get();


    if (snapshot.docs.isNotEmpty) {
      showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: Text(
                "Are You sure".toUpperCase(),
                style: GoogleFonts.raleway(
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
                      var docId = snapshot.docs.first.id;
                      bool isLiked = snapshot.docs.first['Status'] == 1;

                      await collectionRef.doc(docId).update({
                        'Status': isLiked ? 0 : 1,
                      });
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text("Unliked the $currency..!"),
                      ));

                      Navigator.pushNamed(context, '/like');
                    },
                    child: Container(
                      alignment: Alignment.center,
                      child: Text("Unlike".toUpperCase(),
                          style: GoogleFonts.raleway(
                            textStyle: TextStyle(
                                color: Colors.black,
                                fontSize: 15,
                                fontWeight: FontWeight.bold),
                          )),
                      decoration: BoxDecoration(
                          border: Border.all(
                              width: 5,
                              color: Color.fromARGB(255, 189, 156, 8)),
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
      // If currency exists, toggle its like status
    }

    // Update local state to reflect changes
    fetchLikedCurrencies(); // Fetch updated liked statuses
  }

  void fetchLikedCurrencies() async {
    try {
      var collectionRef = FirebaseFirestore.instance
          .collection('Liked')
          .where('User_Id', isEqualTo: widget.id); // Filter by User ID

      var snapshot = await collectionRef.get();

      if (snapshot.docs.isNotEmpty) {
        Map<String, int> tempLikedCurrencies = {};

        for (var doc in snapshot.docs) {
          var data = doc.data();
          if (data.containsKey('currency') && data.containsKey('Status')) {
            tempLikedCurrencies[data['currency']] = data['Status'];
          }
        }

        if (mounted) {
          setState(() {
            likedCurrencies = tempLikedCurrencies;
          });
        }

        print("Liked currencies loaded: $likedCurrencies");
      } else {
        if (mounted) {
          setState(() {
            likedCurrencies = {}; // Set empty if no liked currencies
          });
        }
      }
    } catch (e) {
      print("Error fetching liked currencies: $e");
    }
  }
  


  @override
  void initState() {
    super.initState();
    fetchLikedCurrencies();
  }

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
                          id: widget.id,
                          name: widget.name,
                          email: widget.id,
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
        Column(
          children: [
            SingleChildScrollView(
                child: Column(
              children: [
                SizedBox(
                  height: 15,
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Liked Currencies".toUpperCase(),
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
                      "~~View Liked Currencies".toUpperCase(),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: EdgeInsets.only(left: 15),
                      child: Text(
                        "Select Currency",
                        style: GoogleFonts.raleway(
                          textStyle: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                            fontSize: 14,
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
                    ),
                    Container(
                      padding: EdgeInsets.only(right: 15),
                      // Padding inside the container
                      decoration: BoxDecoration(

                          // Rounded corners
                          ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedFromCurrency2,
                          items: _currencies.map((currency) {
                            return DropdownMenuItem(
                              value: currency,
                              child: Text(
                                currency,
                                style: GoogleFonts.raleway(
                                  textStyle: TextStyle(
                                    color: Colors.white, // Dropdown text color
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) => setState(() {
                            _selectedFromCurrency2 = value!;
                          }),
                          icon: Icon(Icons.arrow_drop_down,
                              color: Color.fromARGB(
                                  255, 111, 92, 4)), // Custom dropdown icon
                          dropdownColor: Colors
                              .black, // Background color of dropdown options
                        ),
                      ),
                    ),
                  ],
                ),
                Container(
                    child: FutureBuilder(
                  future: getdata(),
                  builder: (context, AsyncSnapshot snapshot) {
                    
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                          child: CircularProgressIndicator(
                        color: Color.fromARGB(255, 189, 156, 8),
                      ));
                    }
                    if (snapshot.hasError) {
                      return Center(
                          child: Text("Error: ${snapshot.error}",
                              style: TextStyle(color: Colors.white)));
                    }
                    var rates = snapshot.data["conversion_rates"];
                     

                    double usdTopkr = (rates[_currencies] ?? 1.0).toDouble();
                    List<String> allCurrencies = rates.keys.toList();
                    List<String> filteredCurrencies =
                        allCurrencies.where((currency) {
                      return likedCurrencies != null &&
                          likedCurrencies[currency] == 1;
                    }).toList();
                    int totalPages = (filteredCurrencies.isEmpty)
                        ? 1
                        : (filteredCurrencies.length / _itemsPerPage).ceil();
                    _currentPage = _currentPage.clamp(
                        0, totalPages - 1); // Ensure _currentPage is valid

                    // Apply pagination logic
                    int startIndex = _currentPage * _itemsPerPage;
                    int endIndex = (startIndex + _itemsPerPage)
                        .clamp(0, filteredCurrencies.length);
                    List<String> paginatedCurrencies =
                        filteredCurrencies.sublist(startIndex, endIndex);
                    String formattedLastUpdate = "Unknown";

                    if (snapshot.data["time_last_update_utc"] != null) {
                      try {
                        String rawDateString =
                            snapshot.data["time_last_update_utc"];
                        print("Raw Date String: $rawDateString");

                        // Define the custom date format to match the structure of your string
                        DateFormat format =
                            DateFormat("EEE, dd MMM yyyy HH:mm:ss Z");

                        // Parse the date string
                        DateTime parsedDate = format.parse(rawDateString);

                        // Format the parsed date as needed
                        formattedLastUpdate = DateFormat('yyyy-MM-dd')
                            .format(parsedDate); // Format only the date
                      } catch (e) {
                        print("Error parsing date: $e");
                        formattedLastUpdate = "Invalid Date";
                      }
                    }
                    String formattednextUpdate = "Unknown";
                    if (snapshot.data["time_next_update_utc"] != null) {
                      try {
                        String rawDateString =
                            snapshot.data["time_next_update_utc"];
                        print("Raw Date String: $rawDateString");

                        // Define the custom date format to match the structure of your string
                        DateFormat format =
                            DateFormat("EEE, dd MMM yyyy HH:mm:ss Z");

                        // Parse the date string
                        DateTime parsedDate = format.parse(rawDateString);

                        // Format the parsed date as needed
                        formattednextUpdate = DateFormat('yyyy-MM-dd')
                            .format(parsedDate); // Format only the date
                      } catch (e) {
                        print("Error parsing date: $e");
                        formattednextUpdate = "Invalid Date";
                      }
                    }

                    // Get USD to AFN rate

                    var currencies = rates.keys.toList(); // Get currency codes

                    return likedCurrencies.isEmpty
                        ? Center(
                            child: Text(
                      "No Liked Currencies".toUpperCase(),
                      style: GoogleFonts.raleway(
                        textStyle: TextStyle(
                            color: Color.fromARGB(255, 189, 156, 8),
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                            fontSize: 16,
                          ),
                      ),
                    ),
                          )
                        : Column(children: [
                            SizedBox(
                              height: 600,
                              // Adjust percentage as needed
                              child: ListView.builder(
                                padding: EdgeInsets.symmetric(
                                    vertical: 20, horizontal: 20),
                                itemCount: paginatedCurrencies.length,
                                itemBuilder: (context, index) {
                                  String currency = paginatedCurrencies[index];
                                  double rate = rates[currency];
                                  double convertedRate = (usdTopkr / rate);
                                  int? currentStatus;

                                  return Card(
                                    color: Colors.transparent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    elevation: 4,
                                    child: Container(
                                      padding: EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Color.fromARGB(255, 111, 92, 4),
                                            Colors.white
                                          ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                Colors.black.withOpacity(0.3),
                                            blurRadius: 8,
                                            offset: Offset(3, 3),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            currency.toUpperCase(),
                                            style: GoogleFonts.manrope(
                                              textStyle: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 3,
                                                fontSize: 20,
                                                shadows: [
                                                  Shadow(
                                                      color: Colors.black,
                                                      offset: Offset(2, 2),
                                                      blurRadius: 5),
                                                ],
                                              ),
                                            ),
                                          ),
                                          Text(
                                            "1 $currency = ${convertedRate.toStringAsFixed(4)} $_selectedFromCurrency2",
                                            style: GoogleFonts.manrope(
                                              textStyle: TextStyle(
                                                color: Colors.black,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                "Last Update : $formattedLastUpdate",
                                                style: GoogleFonts.manrope(
                                                  textStyle: TextStyle(
                                                    color: Colors.black,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                "Next Update : $formattednextUpdate",
                                                style: GoogleFonts.manrope(
                                                  textStyle: TextStyle(
                                                    color: Colors.black,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              IconButton(
                                                onPressed: () async {
                                                  toggleLikeStatus(currency);
                                                },
                                                icon: Icon(
                                                  likedCurrencies[currency] == 1
                                                      ? Icons.thumb_up
                                                      : Icons
                                                          .thumb_up_alt_outlined,
                                                  color: likedCurrencies[
                                                              currency] ==
                                                          1
                                                      ? Color.fromARGB(
                                                          255, 189, 156, 8)
                                                      : Colors.black,
                                                ),
                                              ),
                                              Text(
                                                likedCurrencies[currency] == 1
                                                    ? "UnLike".toUpperCase()
                                                    : "LIKE".toUpperCase(),
                                                style: GoogleFonts.raleway(
                                                  textStyle: TextStyle(
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.bold,
                                                    decorationColor:
                                                        likedCurrencies[
                                                                    currency] ==
                                                                1
                                                            ? Color.fromARGB(
                                                                255,
                                                                189,
                                                                156,
                                                                8)
                                                            : Colors.black,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            Container(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  TextButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors
                                          .black, // Dark grey button background
                                      foregroundColor:
                                          Colors.white, // White text
                                    ),
                                    onPressed: _currentPage > 0
                                        ? () => setState(() => _currentPage--)
                                        : null,
                                    child: Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(25),
                                          color:
                                              Color.fromARGB(255, 189, 156, 8)),
                                      child: Icon(
                                        Icons.keyboard_arrow_left_outlined,
                                        color: Colors.black,
                                        size: 40,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors
                                          .black, // Dark grey button background
                                      foregroundColor:
                                          Colors.white, // White text
                                    ),
                                    onPressed: _currentPage < totalPages - 1
                                        ? () => setState(() => _currentPage++)
                                        : null,
                                    child: Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(25),
                                          color:
                                              Color.fromARGB(255, 189, 156, 8)),
                                      child: Icon(
                                        Icons.keyboard_arrow_right_outlined,
                                        color: Colors.black,
                                        size: 40,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ]);
                  },
                )),
              ],
            ))
          ],
        ),
      ]),
    );
  }
}
