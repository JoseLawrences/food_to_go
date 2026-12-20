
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

class _ConfirmationScreenState
    extends State<ConfirmationScreen> {

  Timer? _timer;

  @override
  void initState() {
    super.initState();

    // Automatically return Home after seven seconds.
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

    final isOnlinePayment =
        ticket.paymentMethod ==
        FoodToGoViewModel.onlinePaymentPending;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ORDER CONFIRMATION'),
        automaticallyImplyLeading: false,
      ),

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 500,
            ),

            child: LowFiCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  // SUCCESS ICON

                  Icon(
                    isOnlinePayment
                        ? Icons.pending_outlined
                        : Icons.check_circle_outline,
                    size: 65,
                    color: isOnlinePayment
                        ? Colors.orange
                        : Colors.green,
                  ),

                  const SizedBox(height: 16),

                  Text(
                    isOnlinePayment
                        ? 'Order Recorded!'
                        : 'Order Placed!',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    isOnlinePayment
                        ? 'Your order was recorded, but online payment has not been processed.'
                        : 'Your order ticket has been saved.',
                    textAlign: TextAlign.center,
                  ),

                  const Divider(),

                  // TICKET NUMBER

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

                  const SizedBox(height: 18),

                  // ORDER ITEMS

                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'ORDER ITEMS',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  ...ticket.items.map((item) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 5,
                      ),
                      child: Row(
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

                  // TOTAL

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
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

                  const SizedBox(height: 18),

                  // PAYMENT METHOD

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Theme.of(context).dividerColor,
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'PAYMENT METHOD',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.center,
                          children: [
                            Icon(
                              isOnlinePayment
                                  ? Icons.phone_android
                                  : Icons.storefront_outlined,
                            ),

                            const SizedBox(width: 8),

                            Flexible(
                              child: Text(
                                ticket.paymentMethod,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),

                        if (isOnlinePayment) ...[
                          const SizedBox(height: 8),

                          const Text(
                            'Payment is still pending. No online transaction has been made.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.orange,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ORDER STATUS

                  const Text(
                    'ORDER STATUS',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    ticket.status.toUpperCase(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // RETURN HOME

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
      ),
    );
  }
}
