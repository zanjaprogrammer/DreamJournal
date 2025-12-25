import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../providers/dream_provider.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Dream Patterns'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2E0249), Color(0xFF000000)],
          ),
        ),
        child: Consumer<DreamProvider>(
          builder: (context, provider, child) {
            final dreams = provider.dreams;
            if (dreams.isEmpty) {
              return const Center(child: Text('Belum ada data mimpi.', style: TextStyle(color: Colors.white)));
            }

            // Stats Logic
            final totalDreams = dreams.length;
            final lucidDreams = dreams.where((d) => d.isLucid).length;
            final lucidPercentage = (lucidDreams / totalDreams) * 100;

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 100, 16, 20),
              children: [
                _buildSummaryCard(totalDreams, lucidDreams),
                const SizedBox(height: 20),
                Text(
                  'Lucidity Frequency',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 200,
                  child: PieChart(
                    PieChartData(
                      sections: [
                        PieChartSectionData(
                          value: lucidDreams.toDouble(),
                          title: '${lucidPercentage.toStringAsFixed(1)}%',
                          color: const Color(0xFF9D4EDD),
                          radius: 60,
                          titleStyle: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        PieChartSectionData(
                          value: (totalDreams - lucidDreams).toDouble(),
                          title: '',
                          color: Colors.white.withOpacity(0.1),
                          radius: 50,
                        ),
                      ],
                      sectionsSpace: 2,
                      centerSpaceRadius: 40,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildLegend(const Color(0xFF9D4EDD), 'Lucid'),
                      const SizedBox(width: 20),
                      _buildLegend(Colors.white.withOpacity(0.3), 'Normal'),
                    ],
                  ),
                ),
                
                const SizedBox(height: 40),
                Text(
                  'Top Dream Themes',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                _buildTagAnalysis(dreams),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTagAnalysis(List<dynamic> dreams) {
    // 1. Calculate Tag Frequencies
    final Map<String, int> tagCounts = {};
    for (var dream in dreams) {
      for (var tag in dream.tags) {
        tagCounts[tag] = (tagCounts[tag] ?? 0) + 1;
      }
    }

    if (tagCounts.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          'Tidak ada data tema.\nTambahkan tag pada mimpimu untuk melihat statistik ini.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white.withOpacity(0.5)),
        ),
      );
    }

    // 2. Sort and take top 5
    final sortedTags = tagCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value)); // Descending
    final topTags = sortedTags.take(5).toList();
    final maxCount = topTags.first.value; // For percentage calculation

    // 3. Build UI
    return Column(
      children: topTags.map((entry) {
        final percentage = entry.value / maxCount;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '#${entry.key}',
                    style: const TextStyle(
                      color: Color(0xFFE0AAFF),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${entry.value} dreams',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              LinearPercentIndicator(
                lineHeight: 8.0,
                percent: percentage,
                backgroundColor: Colors.white.withOpacity(0.1),
                progressColor: const Color(0xFF9D4EDD),
                barRadius: const Radius.circular(4),
                padding: EdgeInsets.zero,
                animation: true,
                animationDuration: 1000,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSummaryCard(int total, int lucid) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Total Dreams', total.toString()),
          _buildStatItem('Lucid Dreams', lucid.toString()),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: const Color(0xFFE0AAFF),
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildLegend(Color color, String text) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(color: Colors.white)),
      ],
    );
  }
}
