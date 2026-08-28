import 'package:Maaliyad/pages/login_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final User = FirebaseAuth.instance.currentUser;

  CollectionReference userCollection = FirebaseFirestore.instance.collection(
    'users',
  );

  // SingOut
  Future<void> logOut() async {
    await FirebaseAuth.instance.signOut();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,

        title: const Text(
          "Profile",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),

        leading: const Icon(Icons.grid_view, color: Colors.white),

        actions: const [
          Icon(Icons.notifications_outlined, color: Colors.white),
          SizedBox(width: 20),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          // mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: 80),
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Color(0xff1F1F1F),
                borderRadius: BorderRadius.circular(50),
              ),
              child: Center(
                child: Icon(
                  Icons.person_outline,
                  size: 55,
                  color: Colors.white,
                ),
              ),
            ),

            SizedBox(height: 20),
            Text(
              User?.displayName ?? "User",
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 15),
            Text(
              "${User?.email ?? ""}",
              style: TextStyle(color: Colors.white, fontSize: 20),
            ),

            SizedBox(height: 40),

            GestureDetector(
              onTap: () {
                logOut();
              },
              child: Container(
                width: double.infinity,
                height: 60,
                decoration: BoxDecoration(
                  border: Border.all(width: 1.5, color: Colors.red),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(child: Icon(Icons.logout, color: Colors.red)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
