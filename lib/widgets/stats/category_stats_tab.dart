import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/transaction_provider.dart';

class CategoryStatsTab extends StatelessWidget {
  const CategoryStatsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final numberFormat = NumberFormat.currency(symbol: '€');

    final categoryTotals = provider.categoryTotals;
    final totalExpenses = categoryTotals.values
        .where((amount) => amount < 0)
        .map((amount) => amount.abs())
        .fold(0.0, (a, b) => a + b);

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: categoryTotals.length,
      itemBuilder: (context, index) {
        final category = categoryTotals.keys.elementAt(index);
        final amount = categoryTotals[category]!.abs();
        final percentage = totalExpenses > 0 ? amount / totalExpenses : 0.0;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(category),
                    Text(numberFormat.format(amount)),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: percentage,
                  backgroundColor: Colors.grey[200],
                  color: Colors.blue,
                  minHeight: 8,
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${(percentage * 100).toStringAsFixed(1)}%',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}