import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/tremor_data.dart';

class GraphScreen extends StatefulWidget {
  const GraphScreen({super.key});

  @override
  State<GraphScreen> createState() => _GraphScreenState();
}

class _GraphScreenState extends State<GraphScreen> {
  Map<String, List<int>> hourlyDataPerDay = {};

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();

    // Fakeeeee tremor data for test
    for (int hour = 0; hour < 24; hour++) {
      TremorData.addTremorPoint(
        date: now,
        hour: hour,
        frequency: (hour % 5) + 1,
      );
    }

    _prepareHourlyData();
  }

  void _prepareHourlyData() {
    hourlyDataPerDay.clear();
    final dates = TremorData.getDates().reversed;

    for (var date in dates) {
      hourlyDataPerDay["${date.day}/${date.month}"] =
          TremorData.getHourlyData(date);
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tremor Frequency")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: hourlyDataPerDay.entries.map((entry) {
            final counts = entry.value.map((e) => e.toDouble()).toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Date: ${entry.key}",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 250,
                  child: LineChart(
                    LineChartData(
                      minY: 0,
                      maxY: counts.reduce((a, b) => a > b ? a : b) + 2,
                      minX: 0,
                      maxX: 23,
                      lineBarsData: [
                        LineChartBarData(
                          isCurved: true,
                          spots: counts.asMap().entries
                              .map((e) => FlSpot(e.key.toDouble(), e.value))
                              .toList(),
                          belowBarData: BarAreaData(
                            show: true,
                            color: Colors.deepPurple.withOpacity(0.2),
                          ),
                          dotData: FlDotData(show: true),
                          color: Colors.deepPurple,
                          barWidth: 3,
                        ),
                      ],
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            getTitlesWidget: (value, meta) {
                              int val = value.toInt();
                              if ([0, 4, 8, 12, 16, 20, 23].contains(val)) {
                                return Text(
                                  val.toString(),
                                  style: const TextStyle(fontSize: 12),
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                            getTitlesWidget: (value, meta) => Text(
                              value.toInt().toString(),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                        topTitles:
                            AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles:
                            AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: true,
                        horizontalInterval: 2,
                        verticalInterval: 4,
                      ),
                      borderData: FlBorderData(show: true),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "Min Tremors: ${entry.value.reduce((a, b) => a < b ? a : b)}   "
                  "Max Tremors: ${entry.value.reduce((a, b) => a > b ? a : b)}",
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 32),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
