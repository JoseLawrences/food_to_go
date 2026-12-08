
import 'package:flutter/material.dart';

import '../viewmodels/food_to_go_viewmodel.dart';

class SubCartScreen extends StatelessWidget {
  final FoodToGoViewModel viewModel;

  const SubCartScreen({
    super.key,
    required this.viewModel,
  });

  static Future<void> show(
    BuildContext context,
    FoodToGoViewModel viewModel,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (_) {
        return SubCartScreen(
          viewModel: viewModel,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FractionallySizedBox(
        heightFactor: 0.55,
        child: AnimatedBuilder(
          animation: viewModel,
          builder: (context, child) {
            final item = viewModel.draftCartItem;

            if (item == null) {
              return const Center(
                child: Text('No item selected.'),
              );
            }

            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 45,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurfaceVariant,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'QUICK CART',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () {
                          viewModel.discardDraft();
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),

                  const Divider(),

                  const SizedBox(height: 12),

                  Text(
                    item.food.name,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(item.food.outlet),

                  Text(
                    'PHP ${item.food.price.toStringAsFixed(2)} each',
                  ),

                  const Spacer(),

                  // QUANTITY CONTROLS

                  const Text(
                    'Adjust Quantity',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: viewModel.decreaseDraftQuantity,
                        icon: const Icon(
                          Icons.remove_circle_outline,
                        ),
                        iconSize: 32,
                      ),

                      const SizedBox(width: 20),

                      Text(
                        '${item.quantity}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(width: 20),

                      IconButton(
                        onPressed: viewModel.increaseDraftQuantity,
                        icon: const Icon(
                          Icons.add_circle_outline,
                        ),
                        iconSize: 32,
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // SUBTOTAL

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Subtotal',
                        style: TextStyle(fontSize: 16),
                      ),
                      Text(
                        'PHP ${viewModel.draftTotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const Spacer(),

                  // COMMIT TO MAIN CART

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        await viewModel.commitDraftToCart();

                        if (!context.mounted) return;

                        Navigator.pop(context);

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Item added to your main cart.',
                            ),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(14),
                        child: Text('Add to Cart'),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
