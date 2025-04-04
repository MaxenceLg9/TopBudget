import 'package:budgetapp/widgets/stats/category_stats_tab.dart';
import 'package:budgetapp/widgets/stats/trends_tab.dart';
import 'package:flutter/material.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Statistiques'),
          bottom: TabBar(
            unselectedLabelColor: Colors.grey,
            tabs: const [
              Tab(
                icon: Icon(Icons.pie_chart),
                text: 'Catégories',
              ),
              Tab(
                icon: Icon(Icons.trending_up),
                text: 'Tendances',
              ),
            ],
          ),
        ),
        body: Container(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: const TabBarView(
            children: [
              CategoryStatsTab(),
              TrendsTab(),  // Ajout du TrendsTab
            ],
          ),
        ),
      ),
    );
  }
}