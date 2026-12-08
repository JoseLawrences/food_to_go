
import 'package:flutter/material.dart';

import '../viewmodels/food_to_go_viewmodel.dart';

class SettingsScreen extends StatelessWidget {
  final FoodToGoViewModel viewModel;

  const SettingsScreen({
    super.key,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SETTINGS'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'APPEARANCE',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),

          const SizedBox(height: 12),

          Card(
            child: AnimatedBuilder(
              animation: viewModel,
              builder: (context, child) {
                return SwitchListTile(
                  secondary: Icon(
                    viewModel.isDarkMode
                        ? Icons.dark_mode
                        : Icons.light_mode,
                  ),
                  title: const Text('Dark Mode'),
                  subtitle: Text(
                    viewModel.isDarkMode
                        ? 'Dark grayscale appearance is enabled.'
                        : 'Light appearance is enabled.',
                  ),
                  value: viewModel.isDarkMode,
                  onChanged: (value) {
                    viewModel.toggleDarkMode(value);
                  },
                );
              },
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'ABOUT',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),

          const SizedBox(height: 12),

          const Card(
            child: ListTile(
              leading: Icon(Icons.restaurant_menu),
              title: Text('Food to Go'),
              subtitle: Text(
                'Campus Food Ordering Application',
              ),
            ),
          ),

          const Card(
            child: ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Application Version'),
              subtitle: Text('Version 1.0.0'),
            ),
          ),
        ],
      ),
    );
  }
}
