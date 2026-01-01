import 'package:flutter/material.dart';

class SellWaste extends StatefulWidget {
  const SellWaste({super.key});

  @override
  State<SellWaste> createState() => _SellWasteState();
}

class _SellWasteState extends State<SellWaste> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();

  String? imagePath;
  String? voicePath;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        title: const Text(
          "Sell Crop Waste",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white, // title text white
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.green.shade800, // green background
        iconTheme: const IconThemeData(
          color: Colors.white, // back arrow white
        ),
        elevation: 0, // optional for flat look
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildStepTitle("Step 1: Take a Photo"),
            _buildCard(
              title: "Take a clear photo of your crop residue",
              buttonText: "Take / Upload Photo",
              icon: Icons.camera_alt_rounded,
              onTap: () => setState(() => imagePath = "sample_image.png"),
              filePath: imagePath,
            ),
            const SizedBox(height: 20),

            _buildStepTitle("Step 2: Record Voice"),
            _buildCard(
              title:
                  "Record your voice about residue name, quantity, and price",
              buttonText: "Record Voice",
              icon: Icons.mic_rounded,
              onTap: () => setState(() => voicePath = "sample_voice.mp3"),
              filePath: voicePath,
            ),
            const SizedBox(height: 20),

            _buildStepTitle("Step 3: Enter Details"),
            _buildCard(child: _buildForm()),
            const SizedBox(height: 28),

            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      "Waste item '${_nameController.text}' added successfully ✅",
                    ),
                    backgroundColor: Colors.green.shade700,
                  ),
                );
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade800,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 80,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                "Submit",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Colors.green.shade800,
          ),
        ),
      ),
    );
  }

  Widget _buildCard({
    String? title,
    String? buttonText,
    IconData? icon,
    VoidCallback? onTap,
    String? filePath,
    Widget? child,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Colors.white,
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (title != null)
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, color: Colors.black87),
              ),
            if (title != null) const SizedBox(height: 12),
            if (child != null) child,
            if (onTap != null && buttonText != null && icon != null)
              ElevatedButton.icon(
                onPressed: onTap,
                icon: Icon(icon, size: 26),
                label: Text(
                  buttonText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 22,
                  ),
                ),
              ),
            if (filePath != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  "✅ Added: $filePath",
                  style: const TextStyle(fontSize: 14, color: Colors.green),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Column(
      children: [
        _buildInputRow(
          icon: Icons.grass_rounded,
          hint: "Residue name (e.g. Coconut Shells)",
          controller: _nameController,
        ),
        const SizedBox(height: 12),
        _buildInputRow(
          icon: Icons.scale_rounded,
          hint: "Quantity (e.g. 50 kg)",
          controller: _quantityController,
          keyboard: TextInputType.number,
        ),
        const SizedBox(height: 12),
        _buildInputRow(
          icon: Icons.currency_rupee_rounded,
          hint: "Price per unit (e.g. 100)",
          controller: _priceController,
          keyboard: TextInputType.number,
        ),
      ],
    );
  }

  Widget _buildInputRow({
    required IconData icon,
    required String hint,
    required TextEditingController controller,
    TextInputType? keyboard,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.green.shade700),
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 15, color: Colors.black54),
        filled: true,
        fillColor: Colors.grey.shade100,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
