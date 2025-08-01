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

class Home extends StatefulWidget {
  final String? email;
  final String? name;
  final String? id;
  final String? yourcurrency;
  final String? username;

  const Home(
      {Key? key,
      this.email,
      this.name,
      this.id,
      this.yourcurrency,
      this.username})
      : super(key: key);
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late String _selectedFromCurrency = widget.yourcurrency ?? "USD";
  late String _selectedFromCurrency2 = widget.yourcurrency ?? "USD";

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
  final String _apiKey = '4decc257108f151713341b43';

  Future<void> _convertCurrency() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
      _convertedAmount = 0;
    });

    try {
      final double amount = double.tryParse(_amountController.text) ?? 0;
      if (amount <= 0) {
        throw Exception('Please enter a valid positive number');
      }

      final response = await http.get(Uri.parse(
          'https://v6.exchangerate-api.com/v6/8b479349a6ea485cfb9018d5/latest/$_selectedFromCurrency'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['result'] == 'error') {
          throw Exception(data['error-type']);
        }

        final rates = data['conversion_rates'];
        if (rates == null || !rates.containsKey(_selectedToCurrency)) {
          throw Exception('Currency not found');
        }

        setState(() {
          _convertedAmount = amount * rates[_selectedToCurrency];
        });
      } else {
        throw Exception('Failed to fetch exchange rates');
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> addHistory() async {
    CollectionReference products =
        FirebaseFirestore.instance.collection('History');

    try {
      await products.add({
        'User_Id': widget.id,
        'Amount': _amountController.text,
        'SelectCurrency': _selectedFromCurrency,
        'ConvertedAmount': _convertedAmount.toStringAsFixed(2),
        'ConvertedCurrency': _selectedToCurrency,
        'timestamp': FieldValue.serverTimestamp(), // Add timestamp for sorting
      });
      print("History added successfully!");
    } catch (e) {
      print("Error adding history: $e");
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(width: 2, color: Color.fromARGB(255, 189, 156, 8)),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.only(bottom: 5),
                child: InkWell(
                  onTap: () => Navigator.pushNamed(context, '/'),
                  child: Icon(Icons.home, size: 28, color: Colors.black),
                ),
              ),
            ),
          ],
        ),
      ),
      label: '',
    ),
    BottomNavigationBarItem(
      icon: Align(
        alignment: Alignment.center,
        child: InkWell(
          onTap: () => Navigator.pushNamed(context, '/currencies'),
          child: Icon(Icons.currency_exchange_outlined, size: 28, color: Colors.black),
        ),
      ),
      label: '',
    ),
    BottomNavigationBarItem(
      icon: Align(
        alignment: Alignment.center,
        child: InkWell(
          onTap: () => Navigator.pushNamed(context, '/trend'),
          child: Icon(Icons.trending_up_outlined, size: 28, color: Colors.black),
        ),
      ),
      label: '',
    ),
    BottomNavigationBarItem(
      icon: Align(
        alignment: Alignment.center,
        child: InkWell(
          onTap: () => Navigator.pushNamed(context, '/feedback'),
          child: Icon(Icons.feedback_outlined, size: 28, color: Colors.black),
        ),
      ),
      label: '',
    ),
    BottomNavigationBarItem(
      icon: Align(
        alignment: Alignment.center,
        child: InkWell(
          onTap: () => Navigator.pushNamed(context, '/faqs'),
          child: Icon(Icons.question_answer_outlined, size: 28, color: Colors.black),
        ),
      ),
      label: '',
    ),
    BottomNavigationBarItem(
      icon: Align(
        alignment: Alignment.center,
        child: InkWell(
          onTap: () => Navigator.pushNamed(context, '/contact'),
          child: Icon(Icons.phone_outlined, size: 28, color: Colors.black),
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(height: 10),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          "Converter".toUpperCase(),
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
                          "~~Enter Your Amount".toUpperCase(),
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
                          border: Border.all(color: Colors.black, width: 1)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _amountController,
                              onChanged: (value) async {
                                setState(() {
                                  _isLoading ? null : _convertCurrency();
                                });

                                await Future.delayed(Duration(
                                    milliseconds:
                                        500)); // Allow state to update
                                await addHistory(); // Save to Firebase
                              },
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
                                horizontal: 15,
                                vertical: 15), // Padding inside the container
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [
                                Color.fromARGB(255, 111, 92, 4),
                                Colors.white
                              ]),
                              // Rounded corners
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
                                          color: Colors
                                              .black, // Dropdown text color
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
                                    if (!_isLoading) _convertCurrency();
                                  });

                                  await Future.delayed(Duration(
                                      milliseconds:
                                          500)); // Allow state to update
                                  await addHistory(); // Save to Firebase
                                },

                                icon: Icon(Icons.arrow_drop_down,
                                    color:
                                        Colors.black), // Custom dropdown icon
                                dropdownColor: Colors
                                    .white, // Background color of dropdown options
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Container(
                      height: 40,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(
                            child: Text(
                              'Converted Amount: ${_convertedAmount.toStringAsFixed(2)}', // Otherwise, show converted amount
                              style: GoogleFonts.exo(
                                textStyle: TextStyle(
                                  color: Color.fromARGB(255, 111, 92,
                                      4), // Red for error, white for normal
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 5), // Padding inside the container
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [
                                Color.fromARGB(255, 111, 92, 4),
                                Colors.white
                              ]),
                              // Rounded corners
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedToCurrency,
                                items: _currencies.map((currency) {
                                  return DropdownMenuItem(
                                    value: currency,
                                    child: Text(
                                      currency,
                                      style: GoogleFonts.raleway(
                                        textStyle: TextStyle(
                                          color: Colors.black, // Text color
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) async {
                                  setState(() {
                                    _selectedToCurrency = value!;
                                    if (!_isLoading) _convertCurrency();
                                  });

                                  await Future.delayed(Duration(
                                      milliseconds:
                                          500)); // Allow state to update
                                  await addHistory(); // Save to Firebase
                                },

                                icon: Icon(Icons.arrow_drop_down,
                                    color:
                                        Colors.black), // Custom dropdown icon
                                dropdownColor: Colors
                                    .white, // Background color of dropdown list
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              SizedBox(
                height: 10,
              ),
              Container(
                height: 370,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          "Currencies".toUpperCase(),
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
                          "~~Top Rated Currencies".toUpperCase(),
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
                                        color:
                                            Colors.white, // Dropdown text color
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
                    Expanded(
                        child: FutureBuilder(
                      future: getdata(),
                      builder: (context, AsyncSnapshot snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                        return Center(
                     child: CircularProgressIndicator(color: Color.fromARGB(255, 189, 156, 8),)
                      );
                        }
                        if (snapshot.hasError) {
                          return Center(
                              child: Text("Error: ${snapshot.error}"));
                        }

                        var rates = snapshot.data["conversion_rates"];
                        double usdTopkr =
                            (rates[_currencies] ?? 1.0).toDouble();
                        // Get USD to AFN rate

                        var currencies =
                            rates.keys.toList(); // Get currency codes

                        return Expanded(
                          child: ListView.builder(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            itemCount: (currencies.length > 4
                                    ? 4
                                    : currencies.length) ~/
                                2,
                            itemBuilder: (context, index) {
                              int firstIndex = index * 2;
                              int secondIndex = firstIndex + 1;

                              String firstCurrency = currencies[firstIndex];
                              double firstRate = rates[firstCurrency];
                              double firsttopkr = (usdTopkr / firstRate);

                              String? secondCurrency;
                              double? secondRate;
                              double? secondtopkr;

                              if (secondIndex < currencies.length) {
                                secondCurrency = currencies[secondIndex];
                                secondRate = rates[secondCurrency];
                                secondtopkr = secondRate != null
                                    ? (usdTopkr / secondRate)
                                    : 0;
                              }

                              return Card(
                                color: Colors.transparent,
                                margin: EdgeInsets.only(bottom: 10),
                                // Adjust width

                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Color.fromARGB(255, 111, 92, 4),
                                        Colors.white
                                      ], // Blue gradient
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                    // Rounded edges
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: Offset(3, 3),
                                      ),
                                    ],
                                  ),
                                  child: Card(
                                    color: Colors
                                        .transparent, // Allows gradient background to show
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    elevation: 0, // Avoids double shadow effect
                                    child: Padding(
                                      padding: EdgeInsets.all(12),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          // First Currency
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  firstCurrency.toUpperCase(),
                                                  style: GoogleFonts.manrope(
                                                    textStyle: TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      letterSpacing: 3,
                                                      fontSize: 20,
                                                      shadows: [
                                                        Shadow(
                                                          color: Colors.black,
                                                          offset: Offset(2, 2),
                                                          blurRadius: 5,
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                Text(
                                                  "1 $firstCurrency = ${firsttopkr.toStringAsFixed(2)} $_selectedFromCurrency2",
                                                  style: GoogleFonts.manrope(
                                                    textStyle: TextStyle(
                                                      color: Colors.black,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),

                                          // Second Currency (if available)
                                          if (secondCurrency != null)
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    secondCurrency
                                                        .toUpperCase(),
                                                    style: GoogleFonts.manrope(
                                                      textStyle: TextStyle(
                                                        color: Colors.white,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        letterSpacing: 3,
                                                        fontSize: 20,
                                                        shadows: [
                                                          Shadow(
                                                            color: Colors.black,
                                                            offset:
                                                                Offset(2, 2),
                                                            blurRadius: 5,
                                                          )
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                  Text(
                                                    "1 $secondCurrency = ${secondtopkr!.toStringAsFixed(2)} $_selectedFromCurrency2",
                                                    style: GoogleFonts.manrope(
                                                      textStyle: TextStyle(
                                                        color: Colors.black,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    )),
                    TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/currencies');
                        },
                        child: Container(
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("View More".toUpperCase(),
                                  style: GoogleFonts.raleway(
                                    textStyle: TextStyle(
                                        color: Colors.black,
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold),
                                  )),
                              Icon(
                                Icons.arrow_right_rounded,
                                color: Colors.black,
                                size: 30,
                              )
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
                    SizedBox(
                      height: 20,
                    ),
                  ],
                ),
              ),
              Container(
                height: 180,
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                  Color.fromARGB(255, 111, 92, 4),
                  Color.fromARGB(255, 189, 156, 8),
                ])),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 10),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          "subscribe Sletter ".toUpperCase(),
                          style: GoogleFonts.exo(
                            textStyle: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                              fontSize: 25,
                              shadows: [
                                Shadow(
                                  color: Colors.black,
                                  offset: Offset(3, 3),
                                  blurRadius: 9,
                                )
                              ],
                            ),
                          ),
                        ),
                        Text(
                          "~~subscribe to our newsletter ".toUpperCase(),
                          style: GoogleFonts.raleway(
                            textStyle: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                                fontSize: 10,
                                fontStyle: FontStyle.italic),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    Container(
                      height: 50,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _amountController,
                              onChanged: (value) => setState(() {
                                _isLoading ? null : _convertCurrency();
                              }),
                              keyboardType: TextInputType.numberWithOptions(
                                  decimal: true),
                              decoration: InputDecoration(
                                fillColor: Colors.white,
                                filled: true,
                                prefixIcon: Icon(
                                  Icons.mail_outline_rounded,
                                  size: 20,
                                  color: Colors.black,
                                ),
                                hintText: "E-Mail",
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
                          SizedBox(
                            width: 5,
                          ),
                          GestureDetector(
                              onTap: () {
                                print("ok");
                              },
                              child: Container(
                                alignment: Alignment.center,
                                child: Text("Subscribe".toUpperCase(),
                                    style: GoogleFonts.raleway(
                                      textStyle: TextStyle(
                                          color:
                                              Color.fromARGB(255, 189, 156, 8),
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold),
                                    )),
                                decoration: BoxDecoration(
                                    border: Border.all(
                                        width: 5, color: Colors.black),
                                    borderRadius: BorderRadius.circular(5),
                                    color: Colors.black,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Color.fromARGB(255, 189, 156, 8),
                                        offset: Offset(5, 5),
                                        blurRadius: 9,
                                      )
                                    ]),
                                width: 120,
                              )),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 20,
              ),
            ],
          )
        ],
      ),
      // body: Center(
      //     child: Column(
      //   children: [

      //     SizedBox(
      //       height: 15,
      //     ),
      //     Expanded(
      //       child: Column(
      //         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      //         children: [
      //           Align(
      //             alignment: Alignment.bottomLeft,
      //             child: Padding(
      //               padding: EdgeInsets.only(left: 15),
      //               child: Text(
      //                 "Rated Currencies".toUpperCase(),
      //                 style: GoogleFonts.exo(
      //                   textStyle: TextStyle(
      //                     color: Colors.white,
      //                     fontWeight: FontWeight.bold,
      //                     letterSpacing: 1,
      //                     fontSize: 25,
      //                     shadows: [
      //                       Shadow(
      //                         color: Color.fromARGB(255, 111, 92, 4),
      //                         offset: Offset(3, 3),
      //                         blurRadius: 9,
      //                       )
      //                     ],
      //                   ),
      //                 ),
      //               ),
      //             ),
      //           ),
      //           Row(
      //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //             children: [
      //               Container(
      //                 padding: EdgeInsets.only(left: 15),
      //                 child: Text(
      //                   "Select Currency",
      //                   style: GoogleFonts.raleway(
      //                     textStyle: TextStyle(
      //                       color: Colors.white,
      //                       fontWeight: FontWeight.bold,
      //                       letterSpacing: 1,
      //                       fontSize: 14,
      //                       shadows: [
      //                         Shadow(
      //                           color: Color.fromARGB(255, 111, 92, 4),
      //                           offset: Offset(3, 3),
      //                           blurRadius: 9,
      //                         )
      //                       ],
      //                     ),
      //                   ),
      //                 ),
      //               ),
      //               Container(
      //                 padding: EdgeInsets.only(right: 15),
      //                 // Padding inside the container
      //                 decoration: BoxDecoration(

      //                     // Rounded corners
      //                     ),
      //                 child: DropdownButtonHideUnderline(
      //                   child: DropdownButton<String>(
      //                     value: _selectedFromCurrency2,
      //                     items: _currencies.map((currency) {
      //                       return DropdownMenuItem(
      //                         value: currency,
      //                         child: Text(
      //                           currency,
      //                           style: GoogleFonts.raleway(
      //                             textStyle: TextStyle(
      //                               color: Colors.white, // Dropdown text color
      //                               fontSize: 14,
      //                               fontWeight: FontWeight.bold,
      //                             ),
      //                           ),
      //                         ),
      //                       );
      //                     }).toList(),
      //                     onChanged: (value) => setState(() {
      //                       _selectedFromCurrency2 = value!;
      //                     }),
      //                     icon: Icon(Icons.arrow_drop_down,
      //                         color: Color.fromARGB(
      //                             255, 111, 92, 4)), // Custom dropdown icon
      //                     dropdownColor: Colors
      //                         .black, // Background color of dropdown options
      //                   ),
      //                 ),
      //               ),
      //             ],
      //           ),
      //           Expanded(
      //               child: FutureBuilder(
      //             future: getdata(),
      //             builder: (context, AsyncSnapshot snapshot) {
      //               if (snapshot.connectionState == ConnectionState.waiting) {
      //                 return Center(
      //                   child: SpinKitCircle(color: Colors.red, size: 100),
      //                 );
      //               }
      //               if (snapshot.hasError) {
      //                 return Center(child: Text("Error: ${snapshot.error}"));
      //               }

      //               var rates = snapshot.data["conversion_rates"];
      //               double usdTopkr = (rates[_currencies] ?? 1.0).toDouble();
      //               // Get USD to AFN rate

      //               var currencies = rates.keys.toList(); // Get currency codes

      //               return Expanded(
      //                 child: ListView.builder(
      //                   padding:
      //                       EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      //                   itemCount:
      //                       (currencies.length > 4 ? 4 : currencies.length) ~/
      //                           2,
      //                   itemBuilder: (context, index) {
      //                     int firstIndex = index * 2;
      //                     int secondIndex = firstIndex + 1;

      //                     String firstCurrency = currencies[firstIndex];
      //                     double firstRate = rates[firstCurrency];
      //                     double firsttopkr = (usdTopkr / firstRate);

      //                     String? secondCurrency;
      //                     double? secondRate;
      //                     double? secondtopkr;

      //                     if (secondIndex < currencies.length) {
      //                       secondCurrency = currencies[secondIndex];
      //                       secondRate = rates[secondCurrency];
      //                       secondtopkr = secondRate != null
      //                           ? (usdTopkr / secondRate)
      //                           : 0;
      //                     }

      //                     return SizedBox(
      //                       width: 50, // Adjust width

      //                       child: Container(
      //                         decoration: BoxDecoration(
      //                           gradient: LinearGradient(
      //                             colors: [
      //                               Color.fromARGB(255, 111, 92, 4),
      //                               Colors.white
      //                             ], // Blue gradient
      //                             begin: Alignment.topLeft,
      //                             end: Alignment.bottomRight,
      //                           ),
      //                           borderRadius:
      //                               BorderRadius.circular(16), // Rounded edges
      //                           boxShadow: [
      //                             BoxShadow(
      //                               color: Colors.black.withOpacity(0.3),
      //                               blurRadius: 8,
      //                               offset: Offset(3, 3),
      //                             ),
      //                           ],
      //                         ),
      //                         child: Card(
      //                           color: Colors
      //                               .transparent, // Allows gradient background to show
      //                           shape: RoundedRectangleBorder(
      //                             borderRadius: BorderRadius.circular(16),
      //                           ),
      //                           elevation: 0, // Avoids double shadow effect
      //                           child: Padding(
      //                             padding: EdgeInsets.all(12),
      //                             child: Row(
      //                               mainAxisAlignment:
      //                                   MainAxisAlignment.spaceBetween,
      //                               children: [
      //                                 // First Currency
      //                                 Expanded(
      //                                   child: Column(
      //                                     crossAxisAlignment:
      //                                         CrossAxisAlignment.start,
      //                                     children: [
      //                                       Text(
      //                                         firstCurrency.toUpperCase(),
      //                                         style: GoogleFonts.manrope(
      //                                           textStyle: TextStyle(
      //                                             color: Colors.white,
      //                                             fontWeight: FontWeight.bold,
      //                                             letterSpacing: 3,
      //                                             fontSize: 20,
      //                                             shadows: [
      //                                               Shadow(
      //                                                 color: Colors.black,
      //                                                 offset: Offset(2, 2),
      //                                                 blurRadius: 5,
      //                                               )
      //                                             ],
      //                                           ),
      //                                         ),
      //                                       ),
      //                                       Text(
      //                                         "1 $firstCurrency = ${firsttopkr.toStringAsFixed(2)} $_selectedFromCurrency2",
      //                                         style: GoogleFonts.manrope(
      //                                           textStyle: TextStyle(
      //                                             color: Colors.black,
      //                                             fontWeight: FontWeight.bold,
      //                                             fontSize: 12,
      //                                           ),
      //                                         ),
      //                                       ),
      //                                     ],
      //                                   ),
      //                                 ),

      //                                 // Second Currency (if available)
      //                                 if (secondCurrency != null)
      //                                   Expanded(
      //                                     child: Column(
      //                                       crossAxisAlignment:
      //                                           CrossAxisAlignment.start,
      //                                       children: [
      //                                         Text(
      //                                           secondCurrency.toUpperCase(),
      //                                           style: GoogleFonts.manrope(
      //                                             textStyle: TextStyle(
      //                                               color: Colors.white,
      //                                               fontWeight: FontWeight.bold,
      //                                               letterSpacing: 3,
      //                                               fontSize: 20,
      //                                               shadows: [
      //                                                 Shadow(
      //                                                   color: Colors.black,
      //                                                   offset: Offset(2, 2),
      //                                                   blurRadius: 5,
      //                                                 )
      //                                               ],
      //                                             ),
      //                                           ),
      //                                         ),
      //                                         Text(
      //                                           "1 $secondCurrency = ${secondtopkr!.toStringAsFixed(2)} $_selectedFromCurrency2",
      //                                           style: GoogleFonts.manrope(
      //                                             textStyle: TextStyle(
      //                                               color: Colors.black,
      //                                               fontWeight: FontWeight.bold,
      //                                               fontSize: 12,
      //                                             ),
      //                                           ),
      //                                         ),
      //                                       ],
      //                                     ),
      //                                   ),
      //                               ],
      //                             ),
      //                           ),
      //                         ),
      //                       ),
      //                     );
      //                   },
      //                 ),
      //               );
      //             },
      //           )),
      //         ],
      //       ),
      //     ),
      //   ],
      // )),
    );
  }
}
