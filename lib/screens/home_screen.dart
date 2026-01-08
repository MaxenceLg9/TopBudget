import 'dart:ffi';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/style_provider.dart';
import '../providers/transaction_provider.dart';
import '../screens/add_transaction_screen.dart';
import '../screens/stats_screen.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    await Provider.of<TransactionProvider>(context, listen: false).loadTransactions();
  }

  @override
  Widget build(BuildContext context) {
    final appLocale = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('TopBudget'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearchDialog(context),
          ),
          Switch(
            value: context.read<StyleProvider>().themeData == ThemeData.dark(),
            onChanged: (_) {
              final themeProvider = context.read<StyleProvider>();
              themeProvider.setTheme(
                themeProvider.themeData == ThemeData.light() ? ThemeData.dark() : ThemeData.light(),
              );
            },
          ),
        ],
      ),
      drawer: _buildDrawer(context,appLocale: appLocale),
      body: Column(
        children: [
          _buildBudgetCard(context),
          Expanded(
            child: _buildTransactionsList(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addTransaction(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBudgetCard(BuildContext context) {
    final provider = Provider.of<TransactionProvider>(context);
    final numberFormat = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
    final percentage = provider.budgetPercentage;
    final monthlyExpenses = provider.monthlyExpenses.abs();
    final remainingBudget = provider.budget + provider.monthlyIncome - monthlyExpenses;

    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Budget Initiale Mensuel',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _showBudgetDialog(context),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              numberFormat.format(provider.budget),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: percentage,
                minHeight: 10,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(
                  percentage >= 1.0 ? Colors.red : Colors.green,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Dépensé: ${numberFormat.format(monthlyExpenses)}',
                  style: const TextStyle(color: Colors.grey),
                ),
                Text(
                  'Reste: ${numberFormat.format(remainingBudget)}',
                  style: TextStyle(
                    color: remainingBudget < 0 ? Colors.red : Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Utilisé: ${(percentage * 100).toStringAsFixed(1)}%',
              style: TextStyle(
                color: percentage >= 1.0 ? Colors.red : Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionsList(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        if (provider.transactions.isEmpty) {
          return const Center(
            child: Text('Aucune transaction'),
          );
        }

        return ListView.builder(
          itemCount: provider.transactions.length,
          itemBuilder: (context, index) {
            final transaction = provider.transactions[index];
            return _buildTransactionCard(context, transaction);
          },
        );
      },
    );
  }

  Widget _buildTransactionCard(BuildContext context, ExpenseTransaction transaction) {
    final numberFormat = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
    final isExpense = transaction.amount < 0;

    return Dismissible(
      key: Key(transaction.id.toString()),
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
        Provider.of<TransactionProvider>(context, listen: false)
            .deleteTransaction(transaction.id!);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaction supprimée')),
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: isExpense ? Colors.red : Colors.green,
            child: Icon(
              isExpense ? Icons.remove : Icons.add,
              color: Colors.white,
            ),
          ),
          title: Text(
            transaction.title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            '${transaction.category} - ${DateFormat('dd/MM/yyyy').format(transaction.date)}',
          ),
          trailing: Text(
            numberFormat.format(transaction.amount),
            style: TextStyle(
              color: isExpense ? Colors.red : Colors.green,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          onTap: () => _editTransaction(context, transaction),
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, {required AppLocalizations appLocale}) {
    final provider = Provider.of<TransactionProvider>(context);
    final numberFormat = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Theme.of(context).primaryColor, Theme.of(context).primaryColor.withOpacity(0.7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text(
                  'Budget App',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Budget: ${numberFormat.format(provider.budget)}',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet),
            title: const Text('Transactions'),
            selected: true,
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.insights),
            title: const Text('Statistiques'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const StatsScreen()),
              );
            },
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Mode économie'),
            subtitle: const Text('Alertes de dépassement'),
            value: provider.isEconomyMode,
            onChanged: (value) => provider.toggleEconomyMode(),
            secondary: const Icon(Icons.savings),
          ),
          ListTile(
            title: Text(appLocale.langage),
            subtitle: Text(appLocale.setLangage),
            onTap: () => context.read<StyleProvider>().changeLocale(),
          ),
          Expanded(child: Container()),
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(appLocale.logout),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
    );
  }

  void _showBudgetDialog(BuildContext context) {
    final controller = TextEditingController(
      text: context.read<TransactionProvider>().budget.toString(),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier le budget'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Budget mensuel',
            suffixText: '€',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              final newBudget = double.tryParse(controller.text);
              if (newBudget != null) {
                context.read<TransactionProvider>().setBudget(newBudget);
                Navigator.pop(context);
              }
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  void _showSearchDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rechercher'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Rechercher une transaction',
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),
          onChanged: (value) =>
              context.read<TransactionProvider>().setSearchQuery(value),
        ),
        actions: [
          TextButton(
            onPressed: () {
              context.read<TransactionProvider>().setSearchQuery('');
              Navigator.pop(context);
            },
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _addTransaction(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddTransactionScreen(),
      ),
    );
  }

  void _editTransaction(BuildContext context, ExpenseTransaction transaction) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddTransactionScreen(transaction: transaction),
      ),
    );
  }
}