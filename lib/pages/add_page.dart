import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AddPage extends StatelessWidget {
  const AddPage({super.key});

  // ================================================================
  // ADD TRANSACTION
  // Future<void> addTransaction(BuildContext content, String type) async {
  Future<void> addTransaction(BuildContext context, String type) async {
    final amountController = TextEditingController();
    final categoryController = TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Color(0xff202020),

          title: Text(
            type == 'income' ? 'Add Icome' : 'Add Expnses',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Amout
              TextField(
                controller: amountController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Amout',
                  hintStyle: TextStyle(color: Colors.grey),
                ),
              ),

              SizedBox(height: 15),

              // Category
              TextField(
                controller: categoryController,
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Category',
                  hintStyle: TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ),

          actions: [
            // Cancel button
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: Text("Cancel", style: TextStyle(color: Colors.white)),
            ),

            // Save button
            ElevatedButton(
              onPressed: () async {
                // Check if emty
                if (amountController.text.trim().isEmpty ||
                    categoryController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Please Fill All Fields")),
                  );
                  return;
                }

                // Convert Amount
                final double? amount = double.tryParse(
                  amountController.text.trim(),
                );

                if (amount == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Please enter a valid amount")),
                  );
                  return;
                }

                // Current User
                final user = FirebaseAuth.instance.currentUser;

                if (user == null) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text("Please Login First")));
                  return;
                }

                try {
                  // ==============================================================
                  // Svae to firestore
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(user.uid)
                      .collection('transactions')
                      .add({
                        'amount': amount,
                        'category': categoryController.text.trim(),
                        'type': type,
                        'createdAt': Timestamp.now(),
                        'userId': user.uid,
                      });

                  //  Close popup
                  Navigator.pop(dialogContext);

                  // Success
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        type == 'income'
                            ? 'Income Added SuccessFully'
                            : 'Expenses Addedd Successfully',
                      ),
                      backgroundColor: type == 'income'
                          ? Colors.green
                          : Colors.red,
                    ),
                  );
                  // ==============================================================
                } catch (e) {
                  // Firebase error
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Firebase Error $e"),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: Text("Save"),
            ),
          ],
        );
      },
    );
  }

  // ================================================================

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            "Please Login First",
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,

        title: const Text(
          "Add",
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
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      addTransaction(context, 'income');
                    },
                    child: Container(
                      width: 170,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Color(0xffF0FFE2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          SizedBox(height: 15),
                          Icon(
                            Icons.wallet_outlined,
                            size: 40,
                            color: Colors.green,
                          ),
                          Text(
                            "Add Income",
                            style: TextStyle(
                              color: Color(0xff363636),
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      addTransaction(context, 'expense');
                    },
                    child: Container(
                      width: 170,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Color(0xffFDF4EB),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          SizedBox(height: 15),
                          Icon(
                            Icons.wallet_outlined,
                            size: 40,
                            color: Colors.red,
                          ),
                          Text(
                            "Add Expenses",
                            style: TextStyle(
                              color: Color(0xff363636),
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 25),

            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Last Added",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // =================================================
            // FIREBASE TRANSACTIONS
            // =================================================
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(user.uid)
                    .collection('transactions')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),

                builder: (context, snapshot) {
                  // LOADING
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  // ERROR
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error: ${snapshot.error}',
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  // NO DATA
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text(
                        'No transactions',
                        style: TextStyle(color: Colors.grey),
                      ),
                    );
                  }

                  final transactions = snapshot.data!.docs;

                  // LIST
                  return ListView.builder(
                    itemCount: transactions.length,

                    itemBuilder: (context, index) {
                      final data = transactions[index].data();

                      final bool income = data['type'] == 'income';

                      final double amount =
                          (data['amount'] as num?)?.toDouble() ?? 0;

                      final Timestamp? timestamp =
                          data['createdAt'] as Timestamp?;

                      final String time = timestamp != null
                          ? DateFormat('h:mm a').format(timestamp.toDate())
                          : '';

                      return ListTile(
                        // ICON
                        leading: CircleAvatar(
                          backgroundColor: income ? Colors.green : Colors.red,

                          child: Icon(
                            income ? Icons.arrow_downward : Icons.arrow_upward,

                            color: Colors.white,
                          ),
                        ),

                        // CATEGORY
                        title: Text(
                          data['category'] ?? 'Unknown',

                          style: const TextStyle(color: Colors.white),
                        ),

                        // TIME
                        subtitle: Text(
                          time,

                          style: const TextStyle(color: Colors.grey),
                        ),

                        // AMOUNT
                        trailing: Text(
                          income
                              ? '+\$${amount.toStringAsFixed(2)}'
                              : '-\$${amount.toStringAsFixed(2)}',

                          style: TextStyle(
                            color: income ? Colors.green : Colors.red,

                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
