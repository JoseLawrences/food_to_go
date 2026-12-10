
import 'package:flutter/material.dart';

import '../models/order_ticket.dart';
import '../viewmodels/food_to_go_viewmodel.dart';
import '../widgets/low_fi_card.dart';

import '../models/user_profile.dart';
import '../services/user_service.dart';

class TicketsScreen extends StatelessWidget {
  final FoodToGoViewModel viewModel;

  const TicketsScreen({
    super.key,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('MY ORDER TICKETS'),
          bottom: const TabBar(
            tabs: [
              Tab(
                icon: Icon(Icons.receipt_long),
                text: 'Active',
              ),
              Tab(
                icon: Icon(Icons.archive_outlined),
                text: 'Archived',
              ),
            ],
          ),
        ),
        body: AnimatedBuilder(
          animation: viewModel,
          builder: (context, child) {
            return TabBarView(
              children: [
                _buildTicketList(
                  context,
                  viewModel.activeTickets,
                  false,
                ),
                _buildTicketList(
                  context,
                  viewModel.archivedTickets,
                  true,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTicketList(
    BuildContext context,
    List<OrderTicket> tickets,
    bool isArchived,
  ) {
    if (tickets.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isArchived
                  ? Icons.archive_outlined
                  : Icons.receipt_long,
              size: 55,
              color: Theme.of(context)
                  .colorScheme
                  .onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              isArchived
                  ? 'No archived tickets.'
                  : 'No active tickets available.',
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tickets.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _TicketCard(
            ticket: tickets[index],
            viewModel: viewModel,
            isArchived: isArchived,
          ),
        );
      },
    );
  }
}

class _TicketCard extends StatelessWidget {
  final OrderTicket ticket;
  final FoodToGoViewModel viewModel;
  final bool isArchived;

  const _TicketCard({
    required this.ticket,
    required this.viewModel,
    required this.isArchived,
  });

  Future<bool> _confirmPermanentDelete(
    BuildContext context,
  ) async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: const Text('Delete Ticket Permanently?'),
              content: Text(
                'Are you sure you want to permanently delete '
                '${ticket.ticketId}? This cannot be undone.',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text('Cancel'),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                  onPressed: () {
                    Navigator.pop(dialogContext, true);
                  },
                  child: const Text('Delete Forever'),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  Future<void> _softDelete(BuildContext context) async {
    await viewModel.archiveTicket(ticket.ticketId);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ticket moved to Archived.'),
      ),
    );
  }

  Future<void> _hardDelete(BuildContext context) async {
    final confirmed = await _confirmPermanentDelete(context);

    if (!confirmed || !context.mounted) return;

    await viewModel.deleteTicket(ticket.ticketId);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ticket permanently deleted.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LowFiCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'FOOD TO GO',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const Divider(),

          Text(
            'Ticket ID: ${ticket.ticketId}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          Text(
            'Date: ${ticket.dateCreated.toLocal()}',
          ),

          const SizedBox(height: 12),

          const Text(
            'ORDER ITEMS',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          ...ticket.items.map((item) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                  fontSize: 17,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          const Text(
            'ORDER STATUS',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(
                color: Theme.of(context).dividerColor,
              ),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              ticket.status.toUpperCase(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),

          const SizedBox(height: 12),

          // ACTIVE TICKET:
          // Delete now means SOFT DELETE.

          if (!isArchived) ...[
            if (viewModel.isStaff) ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.autorenew),
                  label: Text(
                    'NEXT STATUS: ${_nextStatus()}',
                  ),
                  onPressed: () async {
                    await viewModel.cycleTicketStatus(
                      ticket.ticketId,
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
            ],

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                ),
                onPressed: () => _softDelete(context),
              ),
            ),
          ],
          
          // ARCHIVED TICKET:
          // Restore or permanently delete.

          if (isArchived) ...[
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.restore),
                    label: const Text('Restore'),
                    onPressed: () async {
                      await viewModel.restoreTicket(
                        ticket.ticketId,
                      );

                      if (!context.mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Ticket restored.'),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.delete_forever),
                    label: const Text('Delete Forever'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                    ),
                    onPressed: () => _hardDelete(context),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _nextStatus() {
    const statuses = [
      'Pending',
      'Preparing',
      'Ready',
      'Completed',
    ];

    final index = statuses.indexOf(ticket.status);

    if (index == -1) return 'Pending';

    return statuses[
        (index + 1) % statuses.length];
  }
}
