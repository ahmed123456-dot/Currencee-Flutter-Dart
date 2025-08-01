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

class history extends StatefulWidget {
  final String? email;
  final String? name;
  final String? id;
  final String? yourcurrency;

  const history({Key? key, this.email, this.name, this.id, this.yourcurrency})
      : super(key: key);

  @override
  State<history> createState() => _historyState();
}



class _historyState extends State<history> {
    final int _limit = 10; // Limit per page
  DocumentSnapshot? _lastDocument;
  DocumentSnapshot? _firstDocument;
  bool _hasMoreData = true;
  bool _isLoading = false;
  List<DocumentSnapshot> _historyDocs = [];

  @override
  
  @override
  late Stream<QuerySnapshot> prodcts;
  void initState() {
    super.initState();
    prodcts = FirebaseFirestore.instance
        .collection('History')
        .where('User_Id',
            isEqualTo: widget.id) // ✅ Now widget.id can be accessed
        .snapshots();
         _fetchHistory();
  }
 
Future<void> _fetchHistory({bool isNextPage = true}) async {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    Query query = FirebaseFirestore.instance
        .collection('History')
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
        _hasMoreData = snapshot.docs.length == _limit; // Check if more data exists
      });
    } else {
      _hasMoreData = false;
    }

    setState(() => _isLoading = false);
  }

  var delete = FirebaseFirestore.instance.collection('History');

  void _delete(String id) async {
    await delete.doc(id).delete();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text("Deleted Successfully..!"),
      
    ));
    Navigator.pushNamed(context,'/save');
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
    body: ListView(
        children: [
          Column(
            children: [
              SizedBox(height: 15),
              Text(
                "Currencies History".toUpperCase(),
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
                "~~View Currencies History".toUpperCase(),
                style: GoogleFonts.raleway(
                  textStyle: TextStyle(
                      color: Color.fromARGB(255, 189, 156, 8),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                      fontSize: 10,
                      fontStyle: FontStyle.italic),
                ),
              ),
              _isLoading
                  ? Center(child: CircularProgressIndicator())
                  : _historyDocs.isEmpty
                      ? Center(child: Container(
                         padding: EdgeInsets.symmetric(
                              vertical: 20, horizontal: 20),
                        child: Text(
                      "No History Founded".toUpperCase(),
                      style: GoogleFonts.raleway(
                        textStyle: TextStyle(
                            color: Color.fromARGB(255, 189, 156, 8),
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                            fontSize: 16,
                          ),
                      ),
                    ),
                      ),)

                      :Container(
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
                                    DateTime parsedDate = timestamp.toDate();
                                    date =
                                        DateFormat('yyyy-MM-dd').format(parsedDate);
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
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.3),
                                          blurRadius: 8,
                                          offset: Offset(3, 3),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              "Amount : ${his['Amount']}",
                                              style: GoogleFonts.exo(
                                                textStyle: TextStyle(
                                                  color: Colors.black,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16,
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 5),
                                            Text(
                                              his['SelectCurrency'] ?? "",
                                              style: GoogleFonts.exo(
                                                textStyle: TextStyle(
                                                  color: Colors.black,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            Text(
                                              "Converted Amount : ${his['ConvertedAmount']}",
                                              style: GoogleFonts.exo(
                                                textStyle: TextStyle(
                                                  color: Color.fromARGB(255, 111, 92, 4),
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 5),
                                            Text(
                                              his['ConvertedCurrency'] ?? "",
                                              style: GoogleFonts.exo(
                                                textStyle: TextStyle(
                                                  color: Color.fromARGB(255, 111, 92, 4),
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              "Date : $date",
                                              style: GoogleFonts.manrope(
                                                textStyle: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            IconButton(
                                              onPressed: () => _delete(id),
                                              icon: Icon(
                                                Icons.delete,
                                                color: const Color.fromARGB(255, 131, 4, 4),
                                                size: 20,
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
                            SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (_firstDocument != null)
                                  TextButton(
                                    onPressed: _isLoading ? null : () => _fetchHistory(isNextPage: false),
                                    child: Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(25),
                                        color: Color.fromARGB(
                                                      255, 189, 156, 8)
                                      ),
                                      child: Icon(Icons.arrow_left,size: 40,color: Colors.black,),
                                    ),
                                  ),
                                SizedBox(width: 10),
                                if (_hasMoreData)
                                  TextButton(
                                  
                                    onPressed: _isLoading ? null : () => _fetchHistory(isNextPage: true),
                                    child: Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(25),
                                        color: Color.fromARGB(
                                                      255, 189, 156, 8)
                                      ),
                                      child: Icon(Icons.arrow_right,size: 40,color: Colors.black,),
                                    ),
                                  ),
                              ],
                            ),
                            
                          ],
                        ),
                      ) 
            ],
          ),
        ],
      ),
    );
  }
}
