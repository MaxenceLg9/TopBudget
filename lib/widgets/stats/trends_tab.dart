import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/transaction_provider.dart';
import 'trend_chart.dart';
import 'package:fl_chart/fl_chart.dart';

class TrendsTab extends StatelessWidget {
  const TrendsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final numberFormat = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSummaryCards(context, provider, numberFormat),
        const SizedBox(height: 16),
        _buildTrendCard(context, provider),
      ],
    );
  }

  Widget _buildSummaryCards(
      BuildContext context,
      TransactionProvider provider,
      NumberFormat numberFormat
      ) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 1.2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      children: [
        _buildSummaryCard(
          context,
          'Revenus',
          numberFormat.format(provider.monthlyIncome),
          Icons.arrow_upward,
          Colors.green,
        ),
        _buildSummaryCard(
          context,
          'Dépenses',
          numberFormat.format(provider.monthlyExpenses.abs()),
          Icons.arrow_downward,
          Colors.red,
        ),
      ],
    );
  }

  Widget _buildSummaryCard(
      BuildContext context,
      String title,
      String amount,
      IconData icon,
      Color color,
      ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min, // Ajouté pour éviter le débordement
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 4),
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                amount,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendCard(BuildContext context, TransactionProvider provider) {
    final labels = _getLastSixMonthsLabels();
    final data = provider.monthlyTrends;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Évolution sur 6 mois',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: TrendChart(
                data: List.generate(6, (index) {
                  return FlSpot(index.toDouble(), data[index]);
                }),
                labels: labels,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<String> _getLastSixMonthsLabels() {
    final now = DateTime.now();
    final labels = <String>[];
    final monthFormat = DateFormat('MMM', 'fr_FR');

    for (var i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i);
      labels.add(monthFormat.format(month));
    }

    return labels;
  }
}