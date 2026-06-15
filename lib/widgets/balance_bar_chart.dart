import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../utils/formatters.dart';

/// Gráfico de barras genérico para exibir um valor por mês.
/// Cada barra fica VERDE se o valor for >= 0 e VERMELHA se for negativo.
///
/// Usado tanto para o "saldo do mês" quanto para o "saldo acumulado"
/// (este último mostra claramente a partir de qual mês o saldo
/// deixou de ser negativo e passou a ser positivo).
class BalanceBarChart extends StatelessWidget {
  final Map<String, double> data;
  final String title;

  const BalanceBarChart({super.key, required this.data, required this.title});

  static const Color positiveColor = Color(0xFF2E7D32);
  static const Color negativeColor = Color(0xFFC62828);

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return SizedBox(
        height: 160,
        child: Center(
          child: Text(
            'Adicione lançamentos para ver "$title"',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54),
          ),
        ),
      );
    }

    final keys = data.keys.toList()..sort();
    final values = keys.map((k) => data[k]!).toList();

    final maxAbs = values
        .map((v) => v.abs())
        .fold<double>(0, (a, b) => a > b ? a : b);
    final chartMax = maxAbs == 0 ? 100.0 : maxAbs * 1.25;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        SizedBox(
          height: 220,
          child: BarChart(
            BarChartData(
              maxY: chartMax,
              minY: -chartMax,
              alignment: BarChartAlignment.spaceAround,
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    return BarTooltipItem(
                      '${formatMonthKey(keys[group.x.toInt()])}\n${formatCurrency(rod.toY)}',
                      const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    );
                  },
                ),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= keys.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          formatMonthKey(keys[index]),
                          style: const TextStyle(fontSize: 10),
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 52,
                    getTitlesWidget: (value, meta) {
                      return Text(_formatAxisValue(value), style: const TextStyle(fontSize: 10));
                    },
                  ),
                ),
              ),
              gridData: FlGridData(
                drawVerticalLine: false,
                horizontalInterval: chartMax / 4,
              ),
              borderData: FlBorderData(show: false),
              barGroups: List.generate(keys.length, (index) {
                final value = values[index];
                return BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      toY: value,
                      color: value >= 0 ? positiveColor : negativeColor,
                      width: 16,
                      borderRadius: const BorderRadius.all(Radius.circular(4)),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
      ],
    );
  }

  String _formatAxisValue(double value) {
    if (value.abs() >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}k';
    }
    return value.toStringAsFixed(0);
  }
}
