import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/transaction.dart';
import '../utils/formatters.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => HistoryScreenState();
}

class HistoryScreenState extends State<HistoryScreen> {
  List<TransactionRecord> _transactions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() => _loading = true);
    final transactions = await DatabaseHelper.instance.getAllTransactions();
    if (!mounted) return;
    setState(() {
      _transactions = transactions;
      _loading = false;
    });
  }

  Future<void> _delete(TransactionRecord transaction) async {
    if (transaction.id == null) return;
    await DatabaseHelper.instance.deleteTransaction(transaction.id!);
    loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Histórico')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _transactions.isEmpty
              ? const Center(
                  child: Text('Nenhum lançamento ainda.\nToque em "+" para adicionar.', textAlign: TextAlign.center),
                )
              : RefreshIndicator(
                  onRefresh: loadData,
                  child: ListView.builder(
                    itemCount: _transactions.length,
                    itemBuilder: (context, index) {
                      final transaction = _transactions[index];
                      final isIncome = transaction.type == 'receita';
                      final color = isIncome ? const Color(0xFF2E7D32) : const Color(0xFFC62828);

                      return Dismissible(
                        key: ValueKey(transaction.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: const Color(0xFFC62828),
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) => _delete(transaction),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: color.withOpacity(0.15),
                            child: Icon(
                              isIncome ? Icons.arrow_upward : Icons.arrow_downward,
                              color: color,
                            ),
                          ),
                          title: Text(transaction.title),
                          subtitle: Text('${transaction.category} · ${formatDate(transaction.date)}'),
                          trailing: Text(
                            '${isIncome ? '+' : '-'} ${formatCurrency(transaction.amount)}',
                            style: TextStyle(fontWeight: FontWeight.bold, color: color),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
