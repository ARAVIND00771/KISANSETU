import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class BuyerAnalyticsScreen extends StatelessWidget {
  const BuyerAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text(
          "Your Purchase Insights",
          style: TextStyle(
            color: Colors.white, // white title
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.green.shade800,
        iconTheme: const IconThemeData(
          color: Colors.white, // back arrow white
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔹 KPI Cards
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildKpiCard("Orders", "32", Icons.shopping_cart, Colors.blue),
                _buildKpiCard(
                  "Spent",
                  "₹12,450",
                  Icons.currency_rupee,
                  Colors.green,
                ),
                _buildKpiCard("Wishlist", "8", Icons.favorite, Colors.pink),
              ],
            ),
            const SizedBox(height: 20),

            // 🔹 Purchase Trend
            _buildSectionTitle("Purchases Over Time"),
            _buildLineChart(),
            const SizedBox(height: 30),

            // 🔹 Favorite Categories
            _buildSectionTitle("Favorite Categories"),
            _buildBarChart(),
            const SizedBox(height: 30),

            // 🔹 Spending Breakdown
            _buildSectionTitle("Spending Breakdown"),
            _buildPieChart(),
            const SizedBox(height: 30),

            // 🔹 Buyer Metrics
            _buildSectionTitle("Purchase Metrics"),
            _buildMetric("Average Order Value", "₹389"),
            _buildMetric("Repeat Purchases", "68%"),
            _buildMetric("Coupons Used", "12"),
            const SizedBox(height: 20),

            // 🔹 Monthly Comparison
            _buildSectionTitle("Monthly Comparison"),
            Text(
              "You spent 10% less compared to last month 🎯",
              style: TextStyle(
                fontSize: 16,
                color: Colors.orange.shade800,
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
                FlSpot(0, 2),
                FlSpot(1, 3),
                FlSpot(2, 5),
                FlSpot(3, 4),
                FlSpot(4, 6),
                FlSpot(5, 5),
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
                  const categories = [
                    "Fruits",
                    "Snacks",
                    "Beverages",
                    "Groceries",
                  ];
                  return Text(categories[value.toInt() % 4]);
                },
              ),
            ),
          ),
          barGroups: [
            BarChartGroupData(
              x: 0,
              barRods: [BarChartRodData(toY: 6, color: Colors.green)],
            ),
            BarChartGroupData(
              x: 1,
              barRods: [BarChartRodData(toY: 8, color: Colors.green)],
            ),
            BarChartGroupData(
              x: 2,
              barRods: [BarChartRodData(toY: 4, color: Colors.green)],
            ),
            BarChartGroupData(
              x: 3,
              barRods: [BarChartRodData(toY: 9, color: Colors.green)],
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
              value: 35,
              color: Colors.green,
              title: "Fruits",
            ),
            PieChartSectionData(
              value: 25,
              color: Colors.orange,
              title: "Snacks",
            ),
            PieChartSectionData(
              value: 20,
              color: Colors.blue,
              title: "Groceries",
            ),
            PieChartSectionData(
              value: 20,
              color: Colors.purple,
              title: "Beverages",
            ),
          ],
        ),
      ),
    );
  }
}
