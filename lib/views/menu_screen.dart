
import 'package:flutter/material.dart';

import '../viewmodels/food_to_go_viewmodel.dart';
import '../widgets/low_fi_card.dart';

import 'cart_screen.dart';
import 'sub_cart_screen.dart';

class MenuScreen extends StatelessWidget {
  final FoodToGoViewModel viewModel;
  final String outlet;

  const MenuScreen({
    super.key,
    required this.viewModel,
    required this.outlet,
  });

  @override
  Widget build(BuildContext context) {
    final foods = viewModel.foodsForOutlet(outlet);

    return Scaffold(
      appBar: AppBar(
        title: Text(outlet),
        actions: [
          AnimatedBuilder(
            animation: viewModel,
            builder: (context, child) {
              return TextButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CartScreen(
                        viewModel: viewModel,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.shopping_cart_outlined),
                label: Text(
                  'Cart (${viewModel.cartCount})',
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '$outlet Menu',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Select food and add it to your order.',
          ),
          const SizedBox(height: 16),

          ...foods.map((food) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: LowFiCard(
                child: Row(
                  children: [
                    const WireframeImage(),
                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            food.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(food.description),
                          Text(
                            'PHP ${food.price.toStringAsFixed(2)}',
                          ),
                        ],
                      ),
                    ),

                    AnimatedBuilder(
                      animation: viewModel,
                      builder: (context, child) {
                        return IconButton(
                          tooltip: 'Add to favorites',
                          onPressed: () {
                            viewModel.toggleFavorite(food);
                          },
                          icon: Icon(
                            viewModel.isFavorite(food.id)
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: viewModel.isFavorite(food.id)
                                ? Colors.red
                                : null,
                          ),
                        );
                      },
                    ),

                    WireframeButton(
                      label: 'Add',
                      onPressed: () async {
                        // Prepare the temporary cart.
                        await viewModel.startDraft(food);

                        if (!context.mounted) return;

                        // Open the temporary cart tray.
                        await SubCartScreen.show(
                          context,
                          viewModel,
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
