import 'package:flutter/material.dart';
import '../../models/crop_item.dart';
import '../../services/api.dart';
import 'cart_page.dart';

class BrowseCategories extends StatefulWidget {
  const BrowseCategories({super.key});

  @override
  State<BrowseCategories> createState() => _BrowseCategoriesState();
}

class _BrowseCategoriesState extends State<BrowseCategories> {
  List<CropItem> crops = [];
  bool _loading = true;
  String? _error;

  final List<Map<String, dynamic>> cart = [];

  @override
  void initState() {
    super.initState();
    _loadListings();
  }

  Future<void> _loadListings() async {
    try {
      final data = await Api.fetchListings();
      final mapped = data.map((m) {
        final name = m['title'] ?? m['name'] ?? 'Unknown';
        final description = m['description'] ?? '';
        final priceRaw = m['price'] ?? 0;
        final price = (priceRaw is num) ? priceRaw.toDouble() : double.tryParse(priceRaw?.toString() ?? '0') ?? 0.0;
        final imageUrl = m['image_url'] ?? m['imageUrl'] ?? 'assets/images/wheat.png';
        final qtyRaw = m['quantity'] ?? m['availableTons'] ?? 0;
        final availableTons = (qtyRaw is num) ? qtyRaw.toDouble() : double.tryParse(qtyRaw?.toString() ?? '0') ?? 0.0;
        return CropItem(
          name: name,
          description: description,
          price: price,
          imageUrl: imageUrl,
          availableTons: availableTons,
        );
      }).toList();
      setState(() {
        crops = mapped;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Widget _buildImage(String url, {BoxFit fit = BoxFit.cover}) {
    if (url.startsWith('http')) {
      return Image.network(url, fit: fit);
    }
    return Image.asset(url, fit: fit);
  }

  void _showItemDetails(CropItem item) {
    int quantity = 1;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: 120, child: _buildImage(item.imageUrl, fit: BoxFit.contain)),
                  const SizedBox(height: 10),
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "Available: ${item.availableTons} tons",
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  Text(item.description, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: () {
                          if (quantity > 1) {
                            setSheetState(() => quantity--);
                          }
                        },
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text(
                        quantity.toString(),
                        style: const TextStyle(fontSize: 18),
                      ),
                      IconButton(
                        onPressed: () {
                          if (quantity < item.availableTons) {
                            setSheetState(() => quantity++);
                          }
                        },
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "₹${(item.price * quantity).toStringAsFixed(0)} total",
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            setState(() {
                              cart.add({"item": item, "quantity": quantity});
                            });
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.shopping_cart_outlined),
                          label: const Text("Add to Cart"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {},
                          child: const Text("Buy Now"),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Buy Crop Residue",
          style: TextStyle(
            color: Colors.white, // Title white
            fontWeight: FontWeight.bold,
            fontSize: 20,
            letterSpacing: 1, // Optional for consistency
          ),
        ),
        backgroundColor: Colors.green.shade800, // Green background
        iconTheme: const IconThemeData(
          color: Colors.white, // Back arrow white
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => CartPage(cartItems: cart)),
              );
            },
            color: Colors.white, // Cart icon white
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : (_error != null)
              ? Center(child: Text('Error: \\${_error}'))
              : (crops.isEmpty)
                  ? const Center(child: Text('No listings found'))
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.75,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: crops.length,
                      itemBuilder: (context, index) {
                        final item = crops[index];
                        return GestureDetector(
                          onTap: () {
                            _showItemDetails(item);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.shade300,
                                  blurRadius: 5,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(16),
                                    ),
                                    child: _buildImage(item.imageUrl, fit: BoxFit.cover),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "₹${item.price.toStringAsFixed(0)} / ton",
                                        style: const TextStyle(
                                            color: Colors.green),
                                      ),
                                    ],
                                  ),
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
