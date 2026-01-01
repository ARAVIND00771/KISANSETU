import 'package:flutter/material.dart';

class SellerAccept extends StatefulWidget {
  const SellerAccept({super.key});

  @override
  State<SellerAccept> createState() => _SellerAcceptState();
}

class _SellerAcceptState extends State<SellerAccept> {
  List<Map<String, dynamic>> orders = [
    {
      "buyer": "Ravi Kumar",
      "item": "Rice",
      "quantity": 10,
      "status": "Pending",
    },
    {
      "buyer": "Anita Sharma",
      "item": "Sugarcane",
      "quantity": 5,
      "status": "Pending",
    },
    {
      "buyer": "Suresh Reddy",
      "item": "Wheat",
      "quantity": 12,
      "status": "Accepted",
    },
  ];

  bool showAcceptedOnly = false; // toggle

  @override
  Widget build(BuildContext context) {
    // filter orders based on toggle
    final displayOrders = showAcceptedOnly
        ? orders.where((order) => order["status"] == "Accepted").toList()
        : orders;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4EE),
      appBar: AppBar(
        title: const Text(
          "Incoming Orders",
          style: TextStyle(
            fontSize: 20, // same as before
            fontWeight: FontWeight.bold, // bold like other screens
            color: Colors.white, // white text
            letterSpacing: 1, // optional, matches your other screens
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.green.shade800, // green background
        iconTheme: const IconThemeData(
          color: Colors.white, // back arrow white
        ),
        elevation: 0, // optional for flat modern look
      ),

      body: Column(
        children: [
          // Toggle buttons
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ChoiceChip(
                  label: const Text("All Orders"),
                  selected: !showAcceptedOnly,
                  onSelected: (val) => setState(() => showAcceptedOnly = !val),
                ),
                const SizedBox(width: 12),
                ChoiceChip(
                  label: const Text("Accepted Orders"),
                  selected: showAcceptedOnly,
                  onSelected: (val) => setState(() => showAcceptedOnly = val),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: displayOrders.length,
              itemBuilder: (context, index) {
                final order = displayOrders[index];

                return Card(
                  color: Colors.white,
                  elevation: 3,
                  shadowColor: Colors.grey.shade300,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Item name & status
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              order["item"],
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: order["status"] == "Accepted"
                                    ? Colors.green.shade50
                                    : Colors.orange.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                order["status"],
                                style: TextStyle(
                                  color: order["status"] == "Accepted"
                                      ? Colors.green.shade800
                                      : Colors.orange.shade800,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Buyer & quantity
                        Text(
                          "Buyer: ${order["buyer"]}",
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Quantity: ${order["quantity"]}",
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.black54,
                          ),
                        ),
                        const Divider(height: 22),

                        if (order["status"] ==
                            "Pending") // show buttons only for pending
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    setState(
                                      () => order["status"] = "Accepted",
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        backgroundColor: Colors.green.shade700,
                                        content: Text(
                                          "Order accepted for ${order["buyer"]}",
                                          style: const TextStyle(
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.check_circle_outline,
                                    size: 22,
                                  ),
                                  label: const Text(
                                    "Accept",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green.shade600,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    setState(() => orders.remove(order));
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        backgroundColor: Colors.red.shade700,
                                        content: Text(
                                          "Order rejected for ${order["buyer"]}",
                                          style: const TextStyle(
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.cancel_outlined,
                                    size: 22,
                                  ),
                                  label: const Text(
                                    "Reject",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red.shade600,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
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
        ],
      ),
    );
  }
}
