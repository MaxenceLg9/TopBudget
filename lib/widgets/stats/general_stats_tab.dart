import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/transaction_provider.dart';
import '../../models/stat_item.dart';

class GeneralStatsTab extends StatelessWidget {
  const GeneralStatsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final numberFormat = NumberFormat.currency(symbol: '€');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildStatCard(
          context,
          [
            StatItem('Revenus', provider.monthlyIncome, Colors.green),
            StatItem('Dépenses', provider.monthlyExpenses, Colors.red),
            StatItem(
              'Solde',
              provider.monthlyBalance,
              provider.monthlyBalance >= 0 ? Colors.green : Colors.red,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildProgressCard(
          context,
          'Budget mensuel',
          provider.monthlyExpenses.abs(),
          provider.budget,
        ),
      ],
    );
  }

  Widget _buildStatCard(BuildContext context, List<StatItem> items) {
    final numberFormat = NumberFormat.currency(symbol: '€');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Résumé mensuel', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(item.label),
                  Text(
                    numberFormat.format(item.value),
                    style: TextStyle(
                      color: item.color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            )).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressCard(
      BuildContext context,
      String title,
      double current,
      double total,
      ) {
    final numberFormat = NumberFormat.currency(symbol: '€');
    final progress = total > 0 ? (current / total).clamp(0.0, 1.0) : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[200],
              color: progress >= 1.0 ? Colors.red : Colors.blue,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(numberFormat.format(current)),
                Text(numberFormat.format(total)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}