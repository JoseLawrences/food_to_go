import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/menu_service.dart';
import '../widgets/low_fi_card.dart';

class ManageMenuScreen extends StatelessWidget {
  final String outletId;
  final String outletName;

  const ManageMenuScreen({
    super.key,
    required this.outletId,
    required this.outletName,
  });

  MenuService get _menu => MenuService();

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _addItem(BuildContext context) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => const _ItemDialog(title: 'Add Menu Item'),
    );
    if (result == null) return;

    try {
      await _menu.addMenuItem(
        outletId: outletId,
        name: result['name']!,
        description: result['description']!,
        price: double.parse(result['price']!),
      );
    } catch (e) {
      if (context.mounted) _toast(context, 'Could not add item: $e');
    }
  }

  Future<void> _editItem(
    BuildContext context,
    String itemId,
    Map<String, dynamic> data,
  ) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => _ItemDialog(
        title: 'Edit Menu Item',
        initialName: (data['name'] ?? '') as String,
        initialDescription: (data['description'] ?? '') as String,
        initialPrice: ((data['price'] ?? 0) as num).toString(),
      ),
    );
    if (result == null) return;

    try {
      await _menu.updateMenuItem(outletId, itemId, {
        'name': result['name']!.trim(),
        'description': result['description']!.trim(),
        'price': double.parse(result['price']!),
      });
    } catch (e) {
      if (context.mounted) _toast(context, 'Could not update item: $e');
    }
  }

  Future<void> _deleteItem(
    BuildContext context,
    String itemId,
    String name,
  ) async {
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Delete item?'),
            content: Text('Delete "$name" from the menu?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirmed) return;

    try {
      await _menu.deleteMenuItem(outletId, itemId);
    } catch (e) {
      if (context.mounted) _toast(context, 'Could not delete item: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('$outletName MENU'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addItem(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _menu.menuStream(outletId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Unable to load menu.\n${snapshot.error}'),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text('No menu items yet. Tap "Add Item".'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data();
              final name = (data['name'] ?? '') as String;
              final description = (data['description'] ?? '') as String;
              final price = ((data['price'] ?? 0) as num).toDouble();
              final isAvailable = (data['isAvailable'] ?? true) as bool;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: LowFiCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            'PHP ${price.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      if (description.isNotEmpty) Text(description),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(isAvailable ? 'Available' : 'Sold out'),
                          Switch(
                            value: isAvailable,
                            onChanged: (value) {
                              _menu.updateMenuItem(
                                outletId,
                                doc.id,
                                {'isAvailable': value},
                              );
                            },
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: 'Edit',
                            icon: const Icon(Icons.edit),
                            onPressed: () =>
                                _editItem(context, doc.id, data),
                          ),
                          IconButton(
                            tooltip: 'Delete',
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                            onPressed: () =>
                                _deleteItem(context, doc.id, name),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _ItemDialog extends StatefulWidget {
  final String title;
  final String initialName;
  final String initialDescription;
  final String initialPrice;

  const _ItemDialog({
    required this.title,
    this.initialName = '',
    this.initialDescription = '',
    this.initialPrice = '',
  });

  @override
  State<_ItemDialog> createState() => _ItemDialogState();
}

class _ItemDialogState extends State<_ItemDialog> {
  late final TextEditingController _name =
      TextEditingController(text: widget.initialName);
  late final TextEditingController _description =
      TextEditingController(text: widget.initialDescription);
  late final TextEditingController _price =
      TextEditingController(text: widget.initialPrice);

  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _price.dispose();
    super.dispose();
  }

  void _save() {
    final price = double.tryParse(_price.text.trim());

    if (_name.text.trim().isEmpty) {
      setState(() => _error = 'Enter a name.');
      return;
    }
    if (price == null || price < 0) {
      setState(() => _error = 'Enter a valid price.');
      return;
    }

    Navigator.pop(context, {
      'name': _name.text,
      'description': _description.text,
      'price': _price.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: _description,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            TextField(
              controller: _price,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Price (PHP)',
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}