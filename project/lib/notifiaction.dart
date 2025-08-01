import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:project/Signup.dart';
import 'package:project/feedback.dart';
import 'package:project/search.dart';
import 'package:shared_preferences/shared_preferences.dart';

class alert extends StatefulWidget {
  final String? email;
  final String? name;
  final String? id;
  final String? yourcurrency;
  final String? username;
  const alert(
      {Key? key,
      this.email,
      this.name,
      this.id,
      this.yourcurrency,
      this.username})
      : super(key: key);

  @override
  State<alert> createState() => _alertState();
}

class _alertState extends State<alert> {
  String _selectedFromCurrency = "USD";
  String _selectedFromCurrency2 = "USD";

  String _selectedToCurrency = 'INR';
  double _amount = 0;
  double _convertedAmount = 0;
  String _errorMessage = '';
  bool _isLoading = false;
  var url = '';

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

  final TextEditingController _amountController = TextEditingController();
  Future<void> notification() async {
    CollectionReference historyRef =
        FirebaseFirestore.instance.collection('Notifiaction');

    try {
      // Fetch real-time exchange rate
      double realTimeRate =
          await getRealTimeExchangeRate(_selectedFromCurrency);

      // Convert user amount to double for accurate comparison
      double userAmount = double.tryParse(_amountController.text) ?? 0.0;

      // Check if there's a matching "Pending" record
      QuerySnapshot querySnapshot = await historyRef
          .where('User_Id', isEqualTo: widget.id)
          .where('SelectCurrency', isEqualTo: _selectedFromCurrency)
          .where('Status',
              isEqualTo: 'Pending') // Find only "Pending" records
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        for (var doc in querySnapshot.docs) {
          // Get the existing amount from Firestore
          double firestoreAmount =
              double.tryParse(doc['Amount'].toString()) ?? 0.0;

          if (userAmount <= firestoreAmount * realTimeRate) {
            // Update status to "Done"
            await historyRef.doc(doc.id).update({'Status': 'Equal'});
            print("Status updated to 'Equal' for ${doc.id}");
          } else {
            print(
                "Amount does not match real-time rate. Status remains 'Pending'.");
          }
        }
      } else {
        // If no match, add a new history entry with "Pending" status
        await historyRef.add({
          'User_Id': widget.id,
          'Amount': _amountController.text,
          'SelectCurrency': _selectedFromCurrency,
          'Status': 'Pending', // Default status
          'timestamp': FieldValue.serverTimestamp(),
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Alert Inersted Successfully ..!"),
        ));

        print("New history entry added as 'Pending'.");
      }
    } catch (e) {
      print("Error adding/updating history: $e");
    }
  }

// Function to fetch real-time exchange rate
  Future<double> getRealTimeExchangeRate(String currency) async {
    try {
      var response = await http.get(Uri.parse(
          'https://v6.exchangerate-api.com/v6/8b479349a6ea485cfb9018d5/latest/${widget.yourcurrency}'));
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        return data["conversion_rates"][currency] ?? 1.0;
      } else {
        print("Failed to fetch exchange rate");
        return 1.0;
      }
    } catch (e) {
      print("Error fetching exchange rate: $e");
      return 1.0;
    }
  }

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
                          id: widget.id,
                          name: widget.name,
                          email: widget.id,
                          yourcurrency: widget.yourcurrency,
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

  final int _limit = 5; // Limit per page
  DocumentSnapshot? _lastDocument;
  DocumentSnapshot? _firstDocument;
  bool _hasMoreData = true;
  bool _isLoading1 = false;
  List<DocumentSnapshot> _historyDocs = [];
  late Stream<QuerySnapshot> prodcts;
  void initState() {
    super.initState();
    prodcts = FirebaseFirestore.instance
        .collection('Notifiaction')
        .where('User_Id',
            isEqualTo: widget.id) // ✅ Now widget.id can be accessed
        .snapshots();
    _fetchHistory();
  }

  Future<void> _fetchHistory({bool isNextPage = true}) async {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    Query query = FirebaseFirestore.instance
        .collection('Notifiaction')
        .where('User_Id', isEqualTo: widget.id)
        .limit(_limit);

    if (_lastDocument != null && isNextPage) {
      query = query.startAfterDocument(_lastDocument!);
    } else if (_firstDocument != null && !isNextPage) {
      query = query.endBeforeDocument(_firstDocument!);
    }

    QuerySnapshot snapshot = await query.get();

    if (snapshot.docs.isNotEmpty) {
      setState(() {
        _historyDocs = snapshot.docs;
        _firstDocument = snapshot.docs.first;
        _lastDocument = snapshot.docs.last;
        _hasMoreData =
            snapshot.docs.length == _limit; // Check if more data exists
      });
    } else {
      _hasMoreData = false;
    }

    setState(() => _isLoading = false);
  }

  var delete = FirebaseFirestore.instance.collection('Notifiaction');

  void _delete(String id) async {
    await delete.doc(id).delete();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text("Deleted Alert Successfully..!"),
    ));
    Navigator.pushNamed(context, '/notifiaction');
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
      body: ListView(
        children: [
          Column(
            children: [
              Container(
                height: 250,
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                  Colors.white,
                  Color.fromARGB(255, 111, 92, 4)
                ])),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    const SizedBox(height: 10),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          "Alert".toUpperCase(),
                          style: GoogleFonts.exo(
                            textStyle: TextStyle(
                              color: Colors.black,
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
                          "~~Enter Your Amount & Currency".toUpperCase(),
                          style: GoogleFonts.raleway(
                            textStyle: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                                fontSize: 10,
                                fontStyle: FontStyle.italic),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 50,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black, width: 1),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _amountController,
                              keyboardType: TextInputType.numberWithOptions(
                                  decimal: true),
                              decoration: InputDecoration(
                                prefixIcon: Icon(
                                  Icons.mail_outline_rounded,
                                  size: 20,
                                  color: Colors.black,
                                ),
                                hintText: "Amount",
                                hintStyle: GoogleFonts.raleway(
                                  textStyle: TextStyle(
                                    color: Colors.black,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                border: OutlineInputBorder(
                                    borderSide: BorderSide.none),
                                enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide.none),
                                focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide.none),
                              ),
                             
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 15, vertical: 15),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Color.fromARGB(255, 111, 92, 4),
                                  Colors.white,
                                ],
                              ),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedFromCurrency,
                                items: _currencies.map((currency) {
                                  return DropdownMenuItem(
                                    value: currency,
                                    child: Text(
                                      currency,
                                      style: GoogleFonts.raleway(
                                        textStyle: TextStyle(
                                          color: Colors.black,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) async {
                                  setState(() {
                                    _selectedFromCurrency = value!;
                                  });
                                 
                                },
                                icon: Icon(Icons.arrow_drop_down,
                                    color: Colors.black),
                                dropdownColor: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        notification(); 
                        Navigator.pushNamed(context,'/notifiaction');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            Color.fromARGB(255, 111, 92, 4), // Button color
                        padding:
                            EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                      ),
                      child: Text(
                        "Add Alerts",
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                  child: Column(children: [
                SizedBox(height: 15),
                Text(
                  "Your Alerts".toUpperCase(),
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
                  "~~View Alerts History".toUpperCase(),
                  style: GoogleFonts.raleway(
                    textStyle: TextStyle(
                        color: Color.fromARGB(255, 189, 156, 8),
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                        fontSize: 10,
                        fontStyle: FontStyle.italic),
                  ),
                ),
                _isLoading1
                    ? Center(child: CircularProgressIndicator())
                    : _historyDocs.isEmpty
                        ? Center(
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  vertical: 20, horizontal: 20),
                              child: Text(
                                "No Notifiaction Founded".toUpperCase(),
                                style: GoogleFonts.raleway(
                                  textStyle: TextStyle(
                                    color: Color.fromARGB(255, 189, 156, 8),
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                          )
                        : Container(
                            padding: EdgeInsets.symmetric(
                                vertical: 20, horizontal: 20),
                            child: Column(
                              children: [
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: NeverScrollableScrollPhysics(),
                                  itemCount: _historyDocs.length,
                                  itemBuilder: (context, index) {
                                    var his = _historyDocs[index];
                                    var id = his.id;
                                    String date = "Unknown";

                                    try {
                                      Timestamp? timestamp = his['timestamp'];
                                      if (timestamp != null) {
                                        DateTime parsedDate =
                                            timestamp.toDate();
                                        date = DateFormat('yyyy-MM-dd')
                                            .format(parsedDate);
                                      }
                                    } catch (e) {
                                      print("Error parsing date: $e");
                                      date = "Invalid Date";
                                    }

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
                                              Colors.white,
                                              Color.fromARGB(255, 111, 92, 4),
                                            ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(16),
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
                                            Row(
                                              children: [
                                                Text(
                                                  "Amount : 1",
                                                  style: GoogleFonts.exo(
                                                    textStyle: TextStyle(
                                                      color: Colors.black,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                                ),
                                                SizedBox(width: 5),
                                                Text(
                                                  widget.yourcurrency ?? "USD",
                                                  style: GoogleFonts.exo(
                                                    textStyle: TextStyle(
                                                      color: Colors.black,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Row(
                                              children: [
                                                Text(
                                                  "Amount : ${his['Amount']}",
                                                  style: GoogleFonts.exo(
                                                    textStyle: TextStyle(
                                                      color: Color.fromARGB(
                                                          255, 111, 92, 4),
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                                SizedBox(width: 5),
                                                Text(
                                                  his['SelectCurrency'] ?? "",
                                                  style: GoogleFonts.exo(
                                                    textStyle: TextStyle(
                                                      color: Color.fromARGB(
                                                          255, 111, 92, 4),
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Text(
                                                        "Status : ",
                                                        style: GoogleFonts.exo(
                                                          textStyle: TextStyle(
                                                            color: Color.fromARGB(
                                                                255,
                                                                111,
                                                                92,
                                                                4), // Red for other statuses
                                                            fontSize: 16,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                      ),
                                                      Text(
                                                        "${his['Status'] ?? ''}",
                                                        style: GoogleFonts.exo(
                                                          textStyle: TextStyle(
                                                            color: his['Status'] ==
                                                                    'Equal'
                                                                ? Colors
                                                                    .green // Brownish color for "Done"
                                                                : Colors
                                                                    .red, // Red for other statuses
                                                            fontSize: 16,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                      ),
                                                    ]),
                                                IconButton(
                                                  onPressed: () => _delete(id),
                                                  icon: Icon(
                                                    Icons.delete,
                                                    color: const Color.fromARGB(
                                                        255, 131, 4, 4),
                                                    size: 20,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Text(
                                              "Date : $date",
                                              style: GoogleFonts.exo(
                                                textStyle: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                SizedBox(height: 20),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (_firstDocument != null)
                                      TextButton(
                                        onPressed: _isLoading
                                            ? null
                                            : () => _fetchHistory(
                                                isNextPage: false),
                                        child: Container(
                                          width: 50,
                                          height: 50,
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(25),
                                              color: Color.fromARGB(
                                                  255, 189, 156, 8)),
                                          child: Icon(
                                            Icons.arrow_left,
                                            size: 40,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
                                    SizedBox(width: 10),
                                    if (_hasMoreData)
                                      TextButton(
                                        onPressed: _isLoading
                                            ? null
                                            : () =>
                                                _fetchHistory(isNextPage: true),
                                        child: Container(
                                          width: 50,
                                          height: 50,
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(25),
                                              color: Color.fromARGB(
                                                  255, 189, 156, 8)),
                                          child: Icon(
                                            Icons.arrow_right,
                                            size: 40,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          )
              ]))
            ],
          )
        ],
      ),
   
    );
  }
}
