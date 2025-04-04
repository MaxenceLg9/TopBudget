import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';

class AddTransactionScreen extends StatefulWidget {
  final ExpenseTransaction? transaction;

  const AddTransactionScreen({super.key, this.transaction});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  String _selectedCategory = 'Loisirs';
  DateTime _selectedDate = DateTime.now();
  String _transactionType = 'expense';
  bool _isRecurring = false;

  final List<String> _categories = [
    'Loisirs',
    'Alimentation',
    'Transport',
    'Logement',
    'Santé',
    'Autres'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.transaction != null) {
      _titleController.text = widget.transaction!.title;
      _amountController.text = widget.transaction!.amount.abs().toString();
      _selectedCategory = widget.transaction!.category;
      _selectedDate = widget.transaction!.date;
      _transactionType = widget.transaction!.amount < 0 ? 'expense' : 'income';
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la transaction'),
        content: const Text('Êtes-vous sûr de vouloir supprimer cette transaction ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              context.read<TransactionProvider>().deleteTransaction(widget.transaction!.id!);
              _showSuccessSnackBar('Transaction supprimée');
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2030),
      locale: const Locale('fr', 'FR'), // Pour avoir le calendrier en français
    );

    if (pickedDate != null && pickedDate != _selectedDate) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  void _saveTransaction() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.parse(_amountController.text) * (_transactionType == 'income' ? 1 : -1);
    final transaction = ExpenseTransaction(
      id: widget.transaction?.id,
      title: _titleController.text,
      amount: amount,
      date: _selectedDate,
      category: _selectedCategory,
    );

    final provider = context.read<TransactionProvider>();

    // Vérification du dépassement de budget si le mode économie est activé
    if (_transactionType == 'expense' && provider.isEconomyMode) {
      final futureExpenses = provider.monthlyExpenses.abs() + amount.abs();
      if (futureExpenses > provider.budget) {
        final shouldProceed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Attention'),
            content: Text(
                'Cette dépense dépassera votre budget mensuel de ${NumberFormat.currency(locale: 'fr_FR', symbol: '€').format(futureExpenses - provider.budget)}. Voulez-vous continuer ?'
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Annuler'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Continuer'),
              ),
            ],
          ),
        );

        if (shouldProceed != true) return;
      }
    }

    await provider.addTransaction(transaction);
    provider.showBudgetAlert(context);

    if (!mounted) return;

    _showSuccessSnackBar(widget.transaction == null ? 'Transaction ajoutée' : 'Transaction modifiée');
    Navigator.pop(context);
  }

  void _deleteTransaction() {
    if (widget.transaction != null) {
      _showDeleteDialog();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.transaction == null ? 'Nouvelle transaction' : 'Modifier transaction'),
        actions: [
          if (widget.transaction != null)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _showDeleteDialog,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Sélection du type de transaction
            Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('Dépense'),
                        value: 'expense',
                        groupValue: _transactionType,
                        onChanged: (value) => setState(() => _transactionType = value!),
                        activeColor: colorScheme.primary,
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('Revenu'),
                        value: 'income',
                        groupValue: _transactionType,
                        onChanged: (value) => setState(() => _transactionType = value!),
                        activeColor: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: 'Titre',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.title),
                      ),
                      validator: (value) => value == null || value.isEmpty ? 'Veuillez entrer un titre' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _amountController,
                      decoration: InputDecoration(
                        labelText: 'Montant',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.euro),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Veuillez entrer un montant';
                        if (double.tryParse(value) == null) return 'Veuillez entrer un nombre valide';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: InputDecoration(
                        labelText: 'Catégorie',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.category),
                      ),
                      items: _categories.map((category) => DropdownMenuItem(value: category, child: Text(category))).toList(),
                      onChanged: (newValue) => setState(() => _selectedCategory = newValue!),
                    ),
                  ],
                ),
              ),
            ),

            Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  // Sélecteur de date simplifié
                  ListTile(
                    leading: Icon(Icons.calendar_today, color: colorScheme.primary),
                    title: const Text('Date'),
                    subtitle: Text(
                      DateFormat('dd/MM/yyyy').format(_selectedDate),
                      style: TextStyle(color: colorScheme.onSurface.withOpacity(0.6)),
                    ),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16, color: colorScheme.primary),
                    onTap: _selectDate,
                  ),
                  const Divider(height: 0),
                  SwitchListTile(
                    title: const Text('Transaction récurrente'),
                    value: _isRecurring,
                    onChanged: (value) => setState(() => _isRecurring = value),
                    secondary: Icon(Icons.repeat, color: colorScheme.primary),
                    activeColor: colorScheme.primary,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Bouton d'action principal
            ElevatedButton.icon(
              onPressed: _saveTransaction,
              icon: Icon(widget.transaction == null ? Icons.add : Icons.save),
              label: Text(widget.transaction == null ? 'Ajouter' : 'Modifier'),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 3,
              ),
            ),

            // Bouton supprimer (visible uniquement en mode édition)
            if (widget.transaction != null) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _deleteTransaction,
                icon: const Icon(Icons.delete),
                label: const Text('Supprimer'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red, width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}