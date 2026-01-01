import 'package:flutter/material.dart';

class DIYIdea {
  final String title;
  final String description;
  final String? videoUrl;

  DIYIdea({required this.title, required this.description, this.videoUrl});
}

class SellerDIYScreen extends StatefulWidget {
  const SellerDIYScreen({super.key});

  @override
  State<SellerDIYScreen> createState() => _SellerDIYScreenState();
}

class _SellerDIYScreenState extends State<SellerDIYScreen> {
  final TextEditingController _controller = TextEditingController();
  List<DIYIdea> _ideas = [];

  void _searchIdeas() {
    String query = _controller.text.trim().toLowerCase();
    if (query.isEmpty) return;

    List<DIYIdea> ideas = [];

    if (query.contains("rice")) {
      ideas = [
        DIYIdea(
          title: "Compost Rice Straw",
          description: "Make organic compost 🌿",
        ),
        DIYIdea(
          title: "Rice Husk Bricks",
          description: "Eco-friendly bricks 🧱",
          videoUrl:
              "https://sample-videos.com/video123/mp4/240/big_buck_bunny_240p_5mb.mp4",
        ),
      ];
    } else if (query.contains("sugarcane")) {
      ideas = [
        DIYIdea(title: "Sugarcane Biofuel", description: "Fuel briquettes 🔥"),
        DIYIdea(title: "Bagasse Paper", description: "Eco fiberboard 📝"),
      ];
    } else {
      ideas = [
        DIYIdea(
          title: "General Composting",
          description: "Recycle any farm waste ♻️",
        ),
      ];
    }

    setState(() => _ideas = ideas);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "DIY Ideas Hub",
          style: TextStyle(
            fontSize: 20, // same as other screens
            fontWeight: FontWeight.bold,
            color: Colors.white, // title white
            letterSpacing: 1, // optional, matches other screens
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.green.shade800, // green background
        iconTheme: const IconThemeData(
          color: Colors.white, // back arrow white
        ),
        elevation: 0, // optional for flat modern look
      ),

      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: "Type or speak waste type...",
                prefixIcon: const Icon(Icons.search, color: Colors.green),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _searchIdeas,
              child: const Text(
                "Show Ideas",
                style: TextStyle(
                  color: Colors.white, // make text white
                  fontWeight: FontWeight.bold, // optional for consistency
                  fontSize: 16, // optional, matches other buttons
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade700, // button background
                minimumSize: const Size(double.infinity, 40),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 12),
            Expanded(
              child: _ideas.isEmpty
                  ? Center(
                      child: Text(
                        "No ideas yet!",
                        style: TextStyle(
                          color: Colors.green.shade700,
                          fontSize: 16,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _ideas.length,
                      itemBuilder: (context, index) {
                        final idea = _ideas[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          color: Colors.green.shade50,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(12),
                            title: Text(
                              idea.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(idea.description),
                            trailing: idea.videoUrl != null
                                ? IconButton(
                                    icon: const Icon(
                                      Icons.play_circle_fill,
                                      color: Colors.green,
                                    ),
                                    onPressed: () {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            "Play video: ${idea.videoUrl}",
                                          ),
                                        ),
                                      );
                                    },
                                  )
                                : null,
                          ),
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
