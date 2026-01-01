import 'package:flutter/material.dart';

class SellerListings extends StatelessWidget {
  const SellerListings({super.key});

  final List<Map<String, dynamic>> sellerItems = const [
    {
      "name": "Wheat Residue",
      "price": 500,
      "availableTons": 12,
      "imageUrl": "assets/images/wheat.png",
    },
    {
      "name": "Rice Straw",
      "price": 400,
      "availableTons": 20,
      "imageUrl": "assets/images/rice.png",
    },
    {
      "name": "Sugarcane Bagasse",
      "price": 600,
      "availableTons": 15,
      "imageUrl": "assets/images/sugarcane.png",
    },
  ];

  @override
  Widget build(BuildContext context) {
    double totalEarnings = sellerItems.fold(
      0,
      (sum, item) => sum + (item["price"] * item["availableTons"]),
    );

    return Scaffold(
      backgroundColor: Colors.yellow[50],
      appBar: AppBar(
        title: const Text(
          "My Crops",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white, // title white
            fontSize: 20,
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
          // Total earnings
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.green[100],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Total Earnings: ",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  "₹$totalEarnings",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[800],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Crop listings
          Expanded(
            child: ListView.builder(
              itemCount: sellerItems.length,
              itemBuilder: (context, index) {
                final item = sellerItems[index];
                return Card(
                  color: Colors.green[50],
                  margin: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        item["imageUrl"],
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(
                      item["name"],
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      "₹${item["price"]} | Tons: ${item["availableTons"]}",
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: Colors.green[700]),
                          onPressed: () {},
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red[400]),
                          onPressed: () {},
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
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green[800],
        onPressed: () {},
        child: const Icon(Icons.add, size: 32),
      ),
    );
  }
}
