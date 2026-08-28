import 'package:Maaliyad/service/transaction_service.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class OverviewPage extends StatefulWidget {
  const OverviewPage({super.key});

  @override
  State<OverviewPage> createState() => _OverviewPageState();
}

class _OverviewPageState extends State<OverviewPage> {
  final TransactionService service = TransactionService();

  String selectedType = 'expense';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,

        leading: const Icon(
          Icons.arrow_back_ios_new,
          color: Colors.white,
          size: 22,
        ),

        title: const Text(
          "Overview",
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: const [
          Icon(Icons.notifications_outlined, color: Colors.white),
          SizedBox(width: 20),
        ],
      ),

      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: service.getTransactions(),

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Text('No Data', style: TextStyle(color: Colors.white)),
            );
          }

          final docs = snapshot.data!.docs;

          final totalIncome = service.calculateIncome(docs);
          final totalExpenses = service.calculateExpenses(docs);

          final filteredDocs = docs.where((doc) {
            return doc.data()['type'] == selectedType;
          }).toList();

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  // ================= TOTAL CARDS =================
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 100,
                          padding: const EdgeInsets.all(18),

                          decoration: BoxDecoration(
                            color: const Color(0xffE9FBE8),
                            borderRadius: BorderRadius.circular(20),
                          ),

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            mainAxisAlignment: MainAxisAlignment.spaceBetween,

                            children: [
                              const Text(
                                "Total Income",
                                style: TextStyle(
                                  color: Color(0xff404040),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),

                              Row(
                                children: [
                                  const Icon(
                                    Icons.arrow_downward,
                                    color: Colors.green,
                                    size: 18,
                                  ),

                                  const SizedBox(width: 5),

                                  Text(
                                    "\$${totalIncome.toStringAsFixed(2)}",
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(width: 16),

                      Expanded(
                        child: Container(
                          height: 100,
                          padding: const EdgeInsets.all(18),

                          decoration: BoxDecoration(
                            color: const Color(0xffFFF4EA),
                            borderRadius: BorderRadius.circular(20),
                          ),

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            mainAxisAlignment: MainAxisAlignment.spaceBetween,

                            children: [
                              const Text(
                                "Total Expenses",
                                style: TextStyle(
                                  color: Color(0xff404040),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),

                              Row(
                                children: [
                                  const Icon(
                                    Icons.arrow_upward,
                                    color: Colors.red,
                                    size: 18,
                                  ),

                                  const SizedBox(width: 5),

                                  Text(
                                    "\$${totalExpenses.toStringAsFixed(2)}",
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ================= FILTER BUTTONS =================
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedType = 'income';
                            });
                          },

                          child: Container(
                            height: 42,

                            decoration: BoxDecoration(
                              color: selectedType == 'income'
                                  ? const Color(0xffE9FBE8)
                                  : const Color(0xff1F1F1F),

                              borderRadius: BorderRadius.circular(10),
                            ),

                            child: Center(
                              child: Text(
                                "Income",
                                style: TextStyle(
                                  color: selectedType == 'income'
                                      ? Colors.black
                                      : Colors.white,

                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 16),

                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedType = 'expense';
                            });
                          },

                          child: Container(
                            height: 42,

                            decoration: BoxDecoration(
                              color: selectedType == 'expense'
                                  ? Colors.red
                                  : const Color(0xff1F1F1F),

                              borderRadius: BorderRadius.circular(10),
                            ),

                            child: const Center(
                              child: Text(
                                "Expenses",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 50),

                  // ================= TITLE =================
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,

                    children: [
                      Text(
                        selectedType == 'expense'
                            ? "All Expenses"
                            : "All Income",

                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const Text(
                        "See All",
                        style: TextStyle(color: Colors.grey, fontSize: 18),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ================= TRANSACTIONS =================
                  if (filteredDocs.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 40),

                        child: Text(
                          "No transactions yet",
                          style: TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      itemCount: filteredDocs.length,

                      shrinkWrap: true,

                      physics: const NeverScrollableScrollPhysics(),

                      itemBuilder: (context, index) {
                        final data = filteredDocs[index].data();

                        final category = data['category'] ?? 'Unknown';

                        final amount =
                            (data['amount'] as num?)?.toDouble() ?? 0;

                        final type = data['type'] ?? 'expense';

                        final isIncome = type == 'income';

                        String time = '';

                        if (data['createdAt'] is Timestamp) {
                          final date = (data['createdAt'] as Timestamp)
                              .toDate();

                          time = DateFormat('hh:mm a').format(date);
                        }

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 18),

                          child: Row(
                            children: [
                              Container(
                                width: 55,
                                height: 55,

                                decoration: BoxDecoration(
                                  color: isIncome ? Colors.green : Colors.red,

                                  borderRadius: BorderRadius.circular(50),
                                ),

                                child: Icon(
                                  isIncome
                                      ? Icons.arrow_downward
                                      : Icons.arrow_upward,

                                  color: Colors.white,
                                  size: 27,
                                ),
                              ),

                              const SizedBox(width: 18),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,

                                  children: [
                                    Text(
                                      category,

                                      maxLines: 1,

                                      overflow: TextOverflow.ellipsis,

                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(height: 5),

                                    Text(
                                      time,

                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              Text(
                                isIncome
                                    ? "+\$${amount.toStringAsFixed(2)}"
                                    : "-\$${amount.toStringAsFixed(2)}",

                                style: TextStyle(
                                  color: isIncome ? Colors.green : Colors.red,

                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
