
import 'package:flutter/material.dart';

import '../viewmodels/food_to_go_viewmodel.dart';
import '../widgets/low_fi_card.dart';
import 'confirmation_screen.dart';

class CartScreen extends StatelessWidget {
  final FoodToGoViewModel viewModel;

  const CartScreen({
    super.key,
    required this.viewModel,
  });

  Future<void> _showPaymentOptions(
    BuildContext context,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              20, 8, 20, 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'CHOOSE PAYMENT METHOD',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Select how you want to pay for this order.',
                ),

                const SizedBox(height: 16),

                OutlinedButton.icon(
                  icon: const Icon(Icons.phone_android),
                  label: const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text('Online Payment'),
                  ),
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    _confirmOnlinePayment(context);
                  },
                ),

                const SizedBox(height: 8),

                ElevatedButton.icon(
                  icon: const Icon(
                    Icons.storefront_outlined,
                  ),
                  label: const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text('Counter Payment'),
                  ),
                  onPressed: () {
                    Navigator.pop(sheetContext);

                    _placeOrder(
                      context,
                      'Counter Payment',
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmOnlinePayment(
    BuildContext context,
  ) async {
    final proceed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Online Payment Placeholder',
          ),
          content: const Text(
            'Online payment is not available yet. '
            'No payment will be charged. '
            'You can still place this order with '
            'Online Payment marked as pending.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Go Back'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Continue'),
            ),
          ],
        );
      },
    );

    if (proceed == true && context.mounted) {
      await _placeOrder(
        context,
        'Online Payment (Pending)',
      );
    }
  }

  Future<void> _placeOrder(
    BuildContext context,
    String paymentMethod,
  ) async {
    final ticket = await viewModel.placeOrder(
      paymentMethod: paymentMethod,
    );

    if (!context.mounted || ticket == null) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ConfirmationScreen(
          ticket: ticket,
          viewModel: viewModel,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('YOUR CART'),
      ),
      body: AnimatedBuilder(
        animation: viewModel,
        builder: (context, child) {
          final items = viewModel.cartItems;

          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.shopping_cart_outlined,
                      size: 55,
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Your cart is empty.',
                      style: TextStyle(fontSize: 18),
                    ),

                    const SizedBox(height: 12),

                    OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text('Continue Shopping'),
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            children: [
              // CART ITEMS

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];

                    return Padding(
                      padding: const EdgeInsets.only(
                        bottom: 12,
                      ),
                      child: LowFiCard(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    item.food.name,
                                    style: const TextStyle(
                                      fontWeight:
                                          FontWeight.bold,
                                      fontSize: 17,
                                    ),
                                  ),
                                ),

                                IconButton(
                                  tooltip: 'Remove item',
                                  padding: EdgeInsets.zero,
                                  constraints:
                                      const BoxConstraints(),
                                  onPressed: () async {
                                    await viewModel
                                        .removeFromCart(
                                      item.food.id,
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.close,
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),

                            Text(
                              item.food.outlet,
                              style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                            ),

                            const SizedBox(height: 10),

                            Text(
                              'Price: PHP ${item.food.price.toStringAsFixed(2)}',
                            ),

                            Text(
                              'Quantity: ${item.quantity}',
                            ),

                            const Divider(),

                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Subtotal',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                Text(
                                  'PHP ${item.subtotal.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // TOTAL AND PAYMENT BUTTON

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: Theme.of(context).dividerColor,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Total: PHP ${viewModel.totalPrice.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    if (viewModel.hasUnavailableItems)
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Text(
                          'Some items are sold out. '
                          'Remove them to proceed.',
                          style: TextStyle(
                            color: Colors.red,
                          ),
                        ),
                      ),

                    const SizedBox(height: 12),

                    ElevatedButton(
                      onPressed:
                          viewModel.hasUnavailableItems
                              ? null
                              : () {
                                  _showPaymentOptions(context);
                                },
                      child: const Padding(
                        padding: EdgeInsets.all(14),
                        child: Text('Proceed to Payment'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
