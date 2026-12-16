import 'package:expensify_lite/providers/finance_provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class SpendLineChart extends StatelessWidget {
  final List<FlSpot> spots;
  final int highlightedIndex;

  const SpendLineChart({
    super.key,
    required this.spots,
    this.highlightedIndex = 3, // Index of the point with the glowing white ring
  });

  @override
  Widget build(BuildContext context) {
    final financeProvider = context.read<FinanceProvider>();
    final symbol = financeProvider.currencySymbol;
    // Calculate dynamic maxY from the highest spot so real dollar values fit cleanly
    final double highestY = spots.isEmpty
        ? 10.0
        : spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);
    final double chartMaxY = highestY > 0 ? highestY * 1.25 : 10.0;

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: const FlTitlesData(show: false),
        minY: 0,
        maxY: chartMaxY,
        clipData:
            const FlClipData.all(), // Keeps the stroke inside the chart box
        // Interactive touch tooltip when user drags across the chart
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) =>
                const Color(0xFF121929).withValues(alpha: 0.85),
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                return LineTooltipItem(
                  '$symbol${spot.y.toStringAsFixed(2)}',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                );
              }).toList();
            },
          ),
        ),

        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true, // Smooth bezier curve
            curveSmoothness: 0.35,
            preventCurveOverShooting:
                true, // Prevents dipping below 0 on flat days
            barWidth: 4,
            isStrokeCapRound: true,

            // Coral -> Bright Cyan -> Mint Green line gradient
            gradient: const LinearGradient(
              colors: [
                Color(0xFFE87A64), // Coral Orange
                Color(0xFF30D5F3), // Bright Cyan
                Color(0xFF3AD29F), // Mint Green
              ],
            ),

            // Show dots on all 7 spots, with a larger highlighted ring on highlightedIndex
            dotData: FlDotData(
              show: true,
              checkToShowDot: (spot, barData) => true,
              getDotPainter: (spot, percent, barData, index) {
                final bool isHighlighted = index == highlightedIndex;
                return FlDotCirclePainter(
                  radius: isHighlighted ? 5.5 : 3.2,
                  color: isHighlighted ? const Color(0xFF30D5F3) : Colors.white,
                  strokeWidth: isHighlighted ? 2.5 : 1.5,
                  strokeColor: isHighlighted
                      ? Colors.white
                      : const Color(0xFF30D5F3),
                );
              },
            ),

            // Soft fade gradient below the curve
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF30D5F3).withValues(alpha: 0.25),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
