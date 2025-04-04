// lib/screens/home_screen.dart
import 'package:budgetapp/providers/style_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';
import '../screens/add_transaction_screen.dart';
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
    Future.microtask(() =>
        Provider.of<TransactionProvider>(context, listen: false).loadTransactions());
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransactionProvider>(context);
    final monthlyTotal = provider.getMonthlyTotal();
    final remainingBudget = provider.budget - monthlyTotal;
    final numberFormat = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Budget App'),
            Text(
              'Reste: ${numberFormat.format(remainingBudget)}',
              style: TextStyle(
                fontSize: 14,
                color: remainingBudget < 0 ? Colors.red : null,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _showBudgetDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearchDialog(context),
          ),
          Switch(
            value: context.read<StyleProvider>().themeData == ThemeData.light(),
            onChanged: (_) {
              final themeProvider = context.read<StyleProvider>();
              themeProvider.setTheme(
                themeProvider.themeData == ThemeData.light() ? ThemeData.dark() : ThemeData.light(),
              );
            },
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: Consumer<TransactionProvider>(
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addTransaction(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final provider = context.read<TransactionProvider>();
    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.green),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Budget App',
                  style: TextStyle(fontSize: 24),
                ),
                const SizedBox(height: 8),
                Text(
                  'Budget mensuel: ${NumberFormat.currency(locale: 'fr_FR', symbol: '€').format(provider.budget)}',
                  style: const TextStyle(),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.money),
            title: const Text('Dépenses'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.pie_chart),
            title: const Text('Statistiques'),
            onTap: () {
              // TODO: Implémenter les statistiques
              Navigator.pop(context);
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
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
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