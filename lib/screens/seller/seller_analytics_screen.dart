import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class SellerAnalyticsScreen extends StatelessWidget {
  const SellerAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text(
          "Analytics Overview",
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

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔹 Quick KPI Cards
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildKpiCard(
                  "Items Sold",
                  "120",
                  Icons.shopping_bag,
                  Colors.blue,
                ),
                _buildKpiCard(
                  "Earnings",
                  "₹25,000",
                  Icons.currency_rupee,
                  Colors.green,
                ),
                _buildKpiCard(
                  "Pending Orders",
                  "5",
                  Icons.pending_actions,
                  Colors.orange,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 🔹 Sales Trend Line Chart
            _buildSectionTitle("Sales Over Time"),
            _buildLineChart(),
            const SizedBox(height: 30),

            // 🔹 Top Selling Items
            _buildSectionTitle("Top Selling Categories"),
            _buildBarChart(),
            const SizedBox(height: 30),

            // 🔹 Waste / Item Breakdown
            _buildSectionTitle("Category Breakdown"),
            _buildPieChart(),
            const SizedBox(height: 30),

            // 🔹 Performance Metrics
            _buildSectionTitle("Performance Metrics"),
            _buildMetric("Average Order Value", "₹210"),
            _buildMetric("Returning Customers", "45%"),
            _buildMetric("Fulfillment Rate", "92%"),
            const SizedBox(height: 20),

            // 🔹 Monthly Comparison
            _buildSectionTitle("Monthly Comparison"),
            Text(
              "Your sales grew +15% compared to last month 🚀",
              style: TextStyle(
                fontSize: 16,
                color: Colors.green.shade800,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------ Widgets ------------------

  Widget _buildKpiCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade300,
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, size: 28, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildMetric(String label, String value) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        label,
        style: const TextStyle(fontSize: 16, color: Colors.black87),
      ),
      trailing: Text(
        value,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget _buildLineChart() {
    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, _) {
                  const days = [
                    "Mon",
                    "Tue",
                    "Wed",
                    "Thu",
                    "Fri",
                    "Sat",
                    "Sun",
                  ];
                  return Text(days[value.toInt() % 7]);
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              isCurved: true,
              color: Colors.green,
              barWidth: 3,
              spots: const [
                FlSpot(0, 3),
                FlSpot(1, 4),
                FlSpot(2, 2),
                FlSpot(3, 5),
                FlSpot(4, 4),
                FlSpot(5, 6),
                FlSpot(6, 7),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBarChart() {
    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, _) {
                  const categories = ["Rice", "Wheat", "Corn", "Sugarcane"];
                  return Text(categories[value.toInt() % 4]);
                },
              ),
            ),
          ),
          barGroups: [
            BarChartGroupData(
              x: 0,
              barRods: [BarChartRodData(toY: 8, color: Colors.green)],
            ),
            BarChartGroupData(
              x: 1,
              barRods: [BarChartRodData(toY: 6, color: Colors.green)],
            ),
            BarChartGroupData(
              x: 2,
              barRods: [BarChartRodData(toY: 9, color: Colors.green)],
            ),
            BarChartGroupData(
              x: 3,
              barRods: [BarChartRodData(toY: 5, color: Colors.green)],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPieChart() {
    return SizedBox(
      height: 200,
      child: PieChart(
        PieChartData(
          sections: [
            PieChartSectionData(
              value: 40,
              color: Colors.green,
              title: "Grains",
            ),
            PieChartSectionData(
              value: 25,
              color: Colors.orange,
              title: "Fruits",
            ),
            PieChartSectionData(
              value: 20,
              color: Colors.blue,
              title: "Vegetables",
            ),
            PieChartSectionData(
              value: 15,
              color: Colors.purple,
              title: "Others",
            ),
          ],
        ),
      ),
    );
  }
}
