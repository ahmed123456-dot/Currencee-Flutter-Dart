import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:project/Signup.dart';
import 'package:project/search.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Contact extends StatefulWidget {
  final String? email;
  final String? name;
final String? id;
  final String? yourcurrency;

  const Contact({Key? key, this.email, this.name,this.id,this.yourcurrency}) : super(key: key);

  @override
  State<Contact> createState() => _ContactState();
}
String? email;
var subjectcontroller = TextEditingController();
late TextEditingController emailcontroller ;
var messagecontrller = TextEditingController();
class _ContactState extends State<Contact> {
  void initState() {
    super.initState();
  
    emailcontroller = TextEditingController(text: widget.email);
  }
 
  var Contact = FirebaseFirestore.instance.collection('Contact');
    final _formKey = GlobalKey<FormState>();

   Future<void> sendmessage() {
    if (_formKey.currentState!.validate()) {
      // Validate all fields
      {
        String subject = subjectcontroller.text;
        String email = emailcontroller.text;
        String Message = messagecontrller.text;
        Contact.add({
          'Subject': subject,
          'EMail': email,
          'Message': Message,
         
        });
        subjectcontroller.clear();
        messagecontrller.clear();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Message Inserted Successfully..!"),
        ));
      }
    }
    return Future.value();
  }void search() {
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
        child: InkWell(
          onTap: () => Navigator.pushNamed(context, '/'),
          child: Icon(Icons.home_outlined, size: 28, color: Colors.black),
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
                  onTap: () => Navigator.pushNamed(context, '/contact'),
                  child: Icon(Icons.phone, size: 28, color: Colors.black),
                ),
              ),
            ),
          ],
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
          SizedBox(
            height: 20,
          ),
          Expanded(
            child: Column(children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        "Contact Now".toUpperCase(),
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
                        "~~Any issue to contact now".toUpperCase(),
                        style: GoogleFonts.raleway(
                          textStyle: TextStyle(
                              color: Color.fromARGB(255, 189, 156, 8),
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                              fontSize: 8,
                              fontStyle: FontStyle.italic),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: Color.fromARGB(255, 189, 156,
                                  8), // Moved color inside BoxDecoration
                              borderRadius: BorderRadius.circular(25),
                              // Optional rounded corners
                            ),
                            child: SizedBox(
                              width: 50, // Added width using SizedBox
                              height: 50, // Optional height for square shape
                              child: Center(
                                child: Icon(
                                  Icons.phone_outlined,
                                  size: 28,
                                  color: Colors
                                      .black, // Changed to white for contrast
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          Text(
                            "PHONE".toUpperCase(),
                            style: GoogleFonts.poppins(
                              textStyle: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                                fontSize: 12,
                                shadows: [
                                  Shadow(
                                    color: Color.fromARGB(255, 111, 92, 4),
                                    offset: Offset(6, 4),
                                    blurRadius: 9,
                                  )
                                ],
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 6,
                          ),
                          Text(
                            "Phone Number\n+92 322 2062319",
                            style: GoogleFonts.poppins(
                              textStyle: TextStyle(
                                color: Color.fromARGB(255, 189, 156, 8),
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                                fontSize: 6,
                              ),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: Color.fromARGB(255, 189, 156,
                                  8), // Moved color inside BoxDecoration
                              borderRadius: BorderRadius.circular(25),
                              // Optional rounded corners
                            ),
                            child: SizedBox(
                              width: 50, // Added width using SizedBox
                              height: 50, // Optional height for square shape
                              child: Center(
                                child: Icon(
                                  Icons.mail_outline,
                                  size: 28,
                                  color: Colors
                                      .black, // Changed to white for contrast
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          Text(
                            "E-Mail".toUpperCase(),
                            style: GoogleFonts.poppins(
                              textStyle: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                                fontSize: 12,
                                shadows: [
                                  Shadow(
                                    color: Color.fromARGB(255, 111, 92, 4),
                                    offset: Offset(6, 4),
                                    blurRadius: 9,
                                  )
                                ],
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 6,
                          ),
                          Text(
                            "Mail Now \n ahmedidrees247@gmail.com",
                            style: GoogleFonts.poppins(
                              textStyle: TextStyle(
                                color: Color.fromARGB(255, 189, 156, 8),
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                                fontSize: 6,
                              ),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: Color.fromARGB(255, 189, 156,
                                  8), // Moved color inside BoxDecoration
                              borderRadius: BorderRadius.circular(25),
                              // Optional rounded corners
                            ),
                            child: SizedBox(
                              width: 50, // Added width using SizedBox
                              height: 50, // Optional height for square shape
                              child: Center(
                                child: Icon(
                                  FontAwesome.globe_solid,
                                  size: 28,
                                  color: Colors
                                      .black, // Changed to white for contrast
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          Text(
                            "Website".toUpperCase(),
                            style: GoogleFonts.poppins(
                              textStyle: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                                fontSize: 12,
                                shadows: [
                                  Shadow(
                                    color: Color.fromARGB(255, 111, 92, 4),
                                    offset: Offset(6, 4),
                                    blurRadius: 9,
                                  )
                                ],
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 6,
                          ),
                          Text(
                            'Click Now\n "www.currensee.com"',
                            style: GoogleFonts.poppins(
                              textStyle: TextStyle(
                                color: Color.fromARGB(255, 189, 156, 8),
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                                fontSize: 6,
                              ),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ],
                  )
                ],
              ),
              SizedBox(
                height: 20,
              ),
              Container(
                width: 400,
                height: 400,
                decoration: BoxDecoration(
                    
                    gradient: LinearGradient(colors: [
                      Color.fromARGB(255, 111, 92, 4),
                      Color.fromARGB(255, 189, 156, 8),
                      
                    ])),
                    child:  Form(
                  key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          "Send Message".toUpperCase(),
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
                          "~~Enter Your Message".toUpperCase(),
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
                    SizedBox(
                      height: 20,
                    ),
                    SizedBox(
                      width: 300, // Set width to avoid overflow
                      child: TextFormField(
                        controller: subjectcontroller,
                        decoration: InputDecoration(
                            fillColor: Colors.white,
                            filled: true,
                            prefixIcon: Icon(
                              Icons.person_outline,
                              size: 20,
                              color: Colors.black,
                            ),
                            label: Text("Subject",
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
                            errorBorder: OutlineInputBorder(
                              // Correct way to add a border
                              borderSide: BorderSide(color: Colors.black),
                            ),
                            errorStyle: GoogleFonts.raleway(
                                color: const Color.fromARGB(255, 131, 4, 4),
                                fontSize: 10,
                                fontWeight: FontWeight.bold)),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Subject is required *";
                          }
                          return null;
                        },
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    SizedBox(
                      width: 300, // Set width to avoid overflow
                      child: TextFormField(
                        controller: emailcontroller,
                        decoration: InputDecoration(
                            fillColor: Colors.white,
                            filled: true,
                            prefixIcon: Icon(
                              Icons.email_outlined,
                              size: 20,
                              color: Colors.black,
                            ),
                            label: Text("E-Mail",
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
                            errorBorder: OutlineInputBorder(
                              // Correct way to add a border
                              borderSide: BorderSide(color: Colors.black),
                            ),
                            errorStyle: GoogleFonts.raleway(
                                color: const Color.fromARGB(255, 131, 4, 4),
                                fontSize: 10,
                                fontWeight: FontWeight.bold)),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "E-Mail is required *";
                          }else if (!RegExp(
                                    r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$")
                                .hasMatch(value)) {
                              return "Enter a valid email *";
                            }
                            return null;
                        },
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    SizedBox(
                      width: 300,
                      // Set width to avoid overflow
                      child: TextFormField(
                        controller: messagecontrller,
                        maxLines: 2,
                        decoration: InputDecoration(
                            fillColor: Colors.white,
                            filled: true,
                            prefixIcon: Icon(
                              Icons.message_outlined,
                              size: 20,
                              color: Colors.black,
                            ),
                            label: Text("Message",
                                style: GoogleFonts.raleway(
                                  textStyle: TextStyle(
                                      color: Colors.black,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold),
                                )),
                            contentPadding: EdgeInsets.all(20),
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
                            errorBorder: OutlineInputBorder(
                              // Correct way to add a border
                              borderSide: BorderSide(color: Colors.black),
                            ),
                            errorStyle: GoogleFonts.raleway(
                                color: const Color.fromARGB(255, 131, 4, 4),
                                fontSize: 10,
                                fontWeight: FontWeight.bold)),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                              return "Message is required *";
                            } else if (value.length < 20) {
                              return "Minimum 20 characters required *";
                            } else if (value.length > 60) {
                              return "Maximum 60 characters allowed *";
                            }
                            return null;
                        },
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    GestureDetector(
                        onTap: () {
                          print("ok");
                          sendmessage();
                        },
                        child: Container(
                          alignment: Alignment.center,
                          child: Text("Send Message".toUpperCase(),
                              style: GoogleFonts.raleway(
                                textStyle: TextStyle(
                                    color: Color.fromARGB(255, 189, 156, 8),
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold),
                              )),
                          decoration: BoxDecoration(
                              border: Border.all(width: 5, color: Colors.black),
                              borderRadius: BorderRadius.circular(5),
                              color: Colors.black,
                              boxShadow: [
                                BoxShadow(
                                  color: Color.fromARGB(
                                                    255, 189, 156, 8),
                                  offset: Offset(5, 5),
                                  blurRadius: 9,
                                )
                              ]),
                          width: 300,
                          height: 40,
                        )),
                  ],
                ),
              ),
          )]),
          )
        ],
      ),
    );
  }
}
