import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  // ============================================================
  // FIRESTORE STREAM
  // ============================================================

  Stream<QuerySnapshot<Map<String, dynamic>>> getTransactions() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Stream.empty();
    }

    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('transactions')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    // ==========================================================
    // USER NOT LOGIN
    // ==========================================================

    if (user == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            'Please Login First',
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
        ),
      );
    }

    // ==========================================================
    // HOME
    // ==========================================================

    return Scaffold(
      backgroundColor: Colors.black,

      // ========================================================
      // APP BAR
      // ========================================================
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,

        title: const Text(
          "Home",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),

        leading: const Icon(Icons.grid_view, color: Colors.white),

        actions: const [
          Icon(Icons.notifications_outlined, color: Colors.white),
          SizedBox(width: 20),
        ],
      ),

      // ========================================================
      // BODY
      // ========================================================
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: getTransactions(),

        builder: (context, snapshot) {
          // ====================================================
          // LOADING
          // ====================================================

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ====================================================
          // ERROR
          // ====================================================

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            );
          }

          // ====================================================
          // GET DATA
          // ====================================================

          final transactions = snapshot.data?.docs ?? [];

          // ====================================================
          // CALCULATE INCOME
          // ====================================================

          double income = 0;

          // ====================================================
          // CALCULATE EXPENSE
          // ====================================================

          double expenses = 0;

          for (var transaction in transactions) {
            final data = transaction.data();

            final double amount = (data['amount'] as num?)?.toDouble() ?? 0;

            final String type = data['type'] ?? '';

            if (type == 'income') {
              income += amount;
            }

            if (type == 'expense') {
              expenses += amount;
            }
          }

          // ====================================================
          // TOTAL BALANCE
          // ====================================================

          final double balance = income - expenses;

          // ====================================================
          // BODY
          // ====================================================

          return Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              children: [
                // =================================================
                // BALANCE CARD
                // =================================================
                Container(
                  width: double.infinity,
                  height: 170,

                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),

                    gradient: const LinearGradient(
                      colors: [Color(0xff8234F4), Color(0xff7FFC01)],
                    ),
                  ),

                  child: Padding(
                    padding: const EdgeInsets.all(30),

                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,

                      children: [
                        // ========================================
                        // TOTAL BALANCE
                        // ========================================
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,

                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                Row(
                                  children: const [
                                    Text(
                                      "Total Balance",
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.black,
                                      ),
                                    ),

                                    Icon(
                                      Icons.arrow_downward_outlined,
                                      color: Colors.black,
                                      size: 18,
                                    ),
                                  ],
                                ),

                                Text(
                                  "\$${balance.toStringAsFixed(2)}",

                                  style: const TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),

                            const Icon(Icons.more_horiz, color: Colors.black),
                          ],
                        ),

                        // ========================================
                        // INCOME + EXPENSE
                        // ========================================
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,

                          children: [
                            // ================================
                            // INCOME
                            // ================================
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 20,
                                      height: 20,

                                      decoration: BoxDecoration(
                                        color: Colors.black,
                                        borderRadius: BorderRadius.circular(10),
                                      ),

                                      child: const Center(
                                        child: Icon(
                                          Icons.arrow_downward,
                                          color: Colors.white,
                                          size: 10,
                                        ),
                                      ),
                                    ),

                                    const SizedBox(width: 5),

                                    const Text(
                                      "Income",
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ],
                                ),

                                Text(
                                  "\$${income.toStringAsFixed(2)}",

                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),

                            // ================================
                            // EXPENSE
                            // ================================
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 20,
                                      height: 20,

                                      decoration: BoxDecoration(
                                        color: Colors.black,
                                        borderRadius: BorderRadius.circular(10),
                                      ),

                                      child: const Center(
                                        child: Icon(
                                          Icons.arrow_upward,
                                          color: Colors.white,
                                          size: 10,
                                        ),
                                      ),
                                    ),

                                    const SizedBox(width: 5),

                                    const Text(
                                      "Expenses",
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ],
                                ),

                                Text(
                                  "\$${expenses.toStringAsFixed(2)}",

                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // =================================================
                // TRANSACTIONS HEADER
                // =================================================
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,

                  children: const [
                    Text(
                      "Transactions",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Text(
                      "See All",
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // =================================================
                // TRANSACTIONS LIST
                // =================================================
                Expanded(
                  child: transactions.isEmpty
                      ? const Center(
                          child: Text(
                            "No transactions yet",
                            style: TextStyle(color: Colors.grey, fontSize: 16),
                          ),
                        )
                      : ListView.builder(
                          itemCount: transactions.length,

                          itemBuilder: (context, index) {
                            final data = transactions[index].data();

                            // ==============================
                            // TYPE
                            // ==============================

                            final String type = data['type'] ?? '';

                            final bool isIncome = type == 'income';

                            // ==============================
                            // AMOUNT
                            // ==============================

                            final double amount =
                                (data['amount'] as num?)?.toDouble() ?? 0;

                            // ==============================
                            // CATEGORY
                            // ==============================

                            final String category =
                                data['category'] ?? 'Unknown';

                            // ==============================
                            // CREATED AT
                            // ==============================

                            final Timestamp? timestamp =
                                data['createdAt'] as Timestamp?;

                            String time = '';

                            if (timestamp != null) {
                              time = DateFormat(
                                'h:mm a',
                              ).format(timestamp.toDate());
                            }

                            // ==============================
                            // LIST TILE
                            // ==============================

                            return ListTile(
                              // ICON
                              leading: CircleAvatar(
                                radius: 25,

                                backgroundColor: isIncome
                                    ? Colors.green
                                    : Colors.red,

                                child: Icon(
                                  isIncome
                                      ? Icons.arrow_downward
                                      : Icons.arrow_upward_sharp,

                                  color: Colors.white,
                                ),
                              ),

                              // CATEGORY
                              title: Text(
                                category,

                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              // TIME
                              subtitle: Text(
                                time,

                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),

                              // AMOUNT
                              trailing: Text(
                                isIncome
                                    ? "+\$${amount.toStringAsFixed(2)}"
                                    : "-\$${amount.toStringAsFixed(2)}",

                                style: TextStyle(
                                  color: isIncome ? Colors.green : Colors.red,

                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
