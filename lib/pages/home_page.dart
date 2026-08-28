import 'package:Maaliyad/pages/login_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final user = FirebaseAuth.instance.currentUser;

  CollectionReference userCollection = FirebaseFirestore.instance.collection(
    'users',
  );

  // Controller input
  final TextEditingController nameController = TextEditingController();

  // Add Data
  Future<void> addName() async {
    if (nameController.text.trim().isEmpty) {
      return;
    }

    await userCollection.add({
      'name': nameController.text.trim(),

      'userId': user!.uid,

      'createAt': Timestamp.now(),
    });

    nameController.clear();
  }

  // Update Data
  Future<void> updateName(String id) async {
    if (nameController.text.trim().isEmpty) {
      return;
    }

    await userCollection.doc(id).update({'name': nameController.text.trim()});

    nameController.clear();
  }

  // Delete Data
  Future<void> deleteName(String id) async {
    await userCollection.doc(id).delete();
  }

  // Dialog Box
  void showDialogBox({String? id, String? oldName}) {
    if (oldName != null) {
      nameController.text = oldName;
    } else {
      nameController.clear();
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),

          title: Text(
            id == null ? "Add Name" : "Update Name",
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.deepPurple,

          content: TextField(
            controller: nameController,

            decoration: InputDecoration(
              hintText: "Enter Name",
              filled: true,
              fillColor: Colors.grey[200],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          actions: [
            ElevatedButton(
              onPressed: () {
                if (nameController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please Fill the input")),
                  );
                  return;
                }
                if (id == null) {
                  addName();
                } else {
                  updateName(id);
                }

                Navigator.pop(context);
              },
              child: Text(id == null ? "Add" : "Update"),
            ),
          ],
        );
      },
    );
  }

  // Sign Out
  Future<void> logOut() async {
    await FirebaseAuth.instance.signOut();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Make Your List",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            onPressed: logOut,
            icon: const Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple,
        onPressed: () {
          showDialogBox();
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),

      body: Column(
        children: [
          SizedBox(height: 20),
          // user email
          Text(
            "Welcome, ${user?.email ?? ""}",
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          SizedBox(height: 20),
          Expanded(
            child: StreamBuilder(
              stream: userCollection
                  .where('userId', isEqualTo: user!.uid)
                  .snapshots(),

              builder: (context, snapshots) {
                if (!snapshots.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                var docs = snapshots.data!.docs;

                if (docs.isEmpty) {
                  return const Center(child: Text("No Data"));
                }

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    var doc = docs[index];
                    return ListTile(
                      title: Text(doc['name']),

                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () {
                              showDialogBox(id: doc.id, oldName: doc['name']);
                            },
                            icon: Icon(Icons.edit, color: Colors.blue),
                          ),

                          IconButton(
                            onPressed: () {
                              deleteName(doc.id);
                            },
                            icon: Icon(Icons.delete, color: Colors.red),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
