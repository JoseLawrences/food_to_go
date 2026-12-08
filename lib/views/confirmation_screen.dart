
import 'dart:async';

import 'package:flutter/material.dart';

import '../models/order_ticket.dart';
import '../viewmodels/food_to_go_viewmodel.dart';
import '../widgets/low_fi_card.dart';

class ConfirmationScreen extends StatefulWidget {
  final OrderTicket ticket;
  final FoodToGoViewModel viewModel;

  const ConfirmationScreen({
    super.key,
    required this.ticket,
    required this.viewModel,
  });

  @override
  State<ConfirmationScreen> createState() =>
      _ConfirmationScreenState();
}

class _ConfirmationScreenState extends State<ConfirmationScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    // Automatically return home after 7 seconds.
    _timer = Timer(
      const Duration(seconds: 7),
      _returnHome,
    );
  }

  void _returnHome() {
    if (!mounted) return;

    Navigator.popUntil(
      context,
      (route) => route.isFirst,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ticket = widget.ticket;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ORDER CONFIRMATION'),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: LowFiCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  size: 65,
                  color: Colors.green,
                ),

                const SizedBox(height: 16),

                const Text(
                  'Order Placed!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Your order ticket has been saved.',
                  textAlign: TextAlign.center,
                ),

                const Divider(),

                const Text(
                  'YOUR TICKET NUMBER',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                SelectableText(
                  ticket.ticketId,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                ...ticket.items.map((item) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${item.quantity}x ${item.name}',
                          ),
                        ),
                        Text(
                          'PHP ${item.subtotal.toStringAsFixed(2)}',
                        ),
                      ],
                    ),
                  );
                }),

                const Divider(),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'TOTAL',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'PHP ${ticket.total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                const Text(
                  'Status: PENDING',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _returnHome,
                    child: const Padding(
                      padding: EdgeInsets.all(14),
                      child: Text('OK'),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Returning to Home automatically in 7 seconds.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
