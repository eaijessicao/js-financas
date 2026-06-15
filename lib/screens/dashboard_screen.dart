import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../utils/formatters.dart';
import '../widgets/balance_bar_chart.dart';
import '../widgets/category_pie_chart.dart';
import '../widgets/summary_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  double _totalBalance = 0;
  double _monthIncome = 0;
  double _monthExpense = 0;
  Map<String, double> _monthlyBalances = {};
  Map<String, double> _cumulativeBalances = {};
  Map<String, double> _categoryExpenses = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() => _loading = true);

    final db = DatabaseHelper.instance;
    final total = await db.getTotalBalance();
    final monthSummary = await db.getCurrentMonthSummary();
    final monthly = await db.getMonthlyBalances();
    final categories = await db.getExpensesByCategory();

    // Calcula o saldo acumulado mês a mês a partir do saldo de cada mês.
    final cumulative = <String, double>{};
    double running = 0;
    final sortedKeys = monthly.keys.toList()..sort();
    for (final key in sortedKeys) {
      running += monthly[key]!;
      cumulative[key] = running;
    }

    if (!mounted) return;
    setState(() {
      _totalBalance = total;
      _monthIncome = monthSummary['income'] ?? 0;
      _monthExpense = monthSummary['expense'] ?? 0;
      _monthlyBalances = monthly;
      _cumulativeBalances = cumulative;
      _categoryExpenses = categories;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Minhas Finanças')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildBalanceCard(),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SummaryCard(
                          label: 'Receitas (mês)',
                          value: _monthIncome,
                          color: const Color(0xFF2E7D32),
                          icon: Icons.arrow_upward,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SummaryCard(
                          label: 'Despesas (mês)',
                          value: _monthExpense,
                          color: const Color(0xFFC62828),
                          icon: Icons.arrow_downward,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: BalanceBarChart(
                        data: _monthlyBalances,
                        title: 'Saldo mensal (receitas - despesas)',
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          BalanceBarChart(
                            data: _cumulativeBalances,
                            title: 'Saldo acumulado (evolução)',
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Verde = saldo positivo · Vermelho = saldo negativo. '
                            'Este gráfico mostra os meses em que você ficou no '
                            'vermelho e a partir de quando passou a ficar no verde.',
                            style: TextStyle(fontSize: 12, color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: CategoryPieChart(data: _categoryExpenses),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
    );
  }

  Widget _buildBalanceCard() {
    final isPositive = _totalBalance >= 0;
    final color = isPositive ? const Color(0xFF2E7D32) : const Color(0xFFC62828);

    return Card(
      color: isPositive ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Saldo total', style: TextStyle(fontSize: 14, color: Colors.black54)),
                const SizedBox(height: 4),
                Text(
                  formatCurrency(_totalBalance),
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
                ),
              ],
            ),
            Icon(
              isPositive ? Icons.trending_up : Icons.trending_down,
              size: 36,
              color: color,
            ),
          ],
        ),
      ),
    );
  }
}
