import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';

class MonthlyTransactionsView extends StatelessWidget {
  const MonthlyTransactionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildMonthSelector(context),
        _buildMonthSummary(context),
        _buildTransactionsList(context),
      ],
    );
  }

  Widget _buildMonthSelector(BuildContext context) {
    final provider = context.watch<TransactionProvider>();

    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () => provider.previousMonth(),
            ),
            Text(
              provider.selectedMonthFormatted,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () => provider.nextMonth(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthSummary(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final numberFormat = NumberFormat.currency(symbol: '€');

    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Revenus:', style: Theme.of(context).textTheme.titleMedium),
                Text(
                  numberFormat.format(provider.monthlyIncome),
                  style: const TextStyle(color: Colors.green),
                ),
              ],
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Dépenses:', style: Theme.of(context).textTheme.titleMedium),
                Text(
                  numberFormat.format(provider.monthlyExpenses),
                  style: const TextStyle(color: Colors.red),
                ),
              ],
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Solde:', style: Theme.of(context).textTheme.titleMedium),
                Text(
                  numberFormat.format(provider.monthlyBalance),
                  style: TextStyle(
                    color: provider.monthlyBalance >= 0 ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionsList(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final numberFormat = NumberFormat.currency(symbol: '€');

    return Expanded(
      child: ListView.builder(
        itemCount: provider.transactions.length,
        itemBuilder: (context, index) {
          final transaction = provider.transactions[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: transaction.amount >= 0 ? Colors.green : Colors.red,
                child: Icon(
                  transaction.amount >= 0 ? Icons.add : Icons.remove,
                  color: Colors.white,
                ),
              ),
              title: Text(transaction.title),
              subtitle: Text(
                '${transaction.category} • ${DateFormat('dd/MM/yyyy').format(transaction.date)}',
              ),
              trailing: Text(
                numberFormat.format(transaction.amount),
                style: TextStyle(
                  color: transaction.amount >= 0 ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}