import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../services/menu_service.dart';
import '../viewmodels/food_to_go_viewmodel.dart';
import '../widgets/low_fi_card.dart';
import 'manage_menu_screen.dart';

class ManageOutletsScreen extends StatelessWidget {
  final FoodToGoViewModel viewModel;
  final UserProfile profile;

  const ManageOutletsScreen({
    super.key,
    required this.viewModel,
    required this.profile,
  });

  MenuService get _menu => MenuService();

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _addOutlet(BuildContext context) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => const _OutletDialog(title: 'Add Outlet'),
    );
    if (result == null) return;

    try {
      await _menu.addOutlet(
        name: result['name']!,
        description: result['description']!,
        ownerUid: profile.uid,
      );
    } catch (e) {
      if (context.mounted) _toast(context, 'Could not add outlet: $e');
    }
  }

  Future<void> _editOutlet(
    BuildContext context,
    String id,
    Map<String, dynamic> data,
  ) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => _OutletDialog(
        title: 'Edit Outlet',
        initialName: (data['name'] ?? '') as String,
        initialDescription: (data['description'] ?? '') as String,
      ),
    );
    if (result == null) return;

    try {
      await _menu.updateOutlet(id, {
        'name': result['name']!.trim(),
        'description': result['description']!.trim(),
      });
    } catch (e) {
      if (context.mounted) _toast(context, 'Could not update outlet: $e');
    }
  }

  Future<void> _deleteOutlet(
    BuildContext context,
    String id,
    String name,
  ) async {
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Delete outlet?'),
            content: Text(
              'Delete "$name" and all of its menu items? '
              'This cannot be undone.',
            ),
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
      await _menu.deleteOutlet(id);
    } catch (e) {
      if (context.mounted) _toast(context, 'Could not delete outlet: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MANAGE OUTLETS'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addOutlet(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Outlet'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _menu.outletsStream(
          uid: profile.uid,
          isAdmin: profile.isAdmin,
        ),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Unable to load outlets.\n${snapshot.error}'),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text('No outlets yet. Tap "Add Outlet".'),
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
              final isActive = (data['isActive'] ?? true) as bool;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: LowFiCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (description.isNotEmpty) Text(description),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Text('Open for orders'),
                          Switch(
                            value: isActive,
                            onChanged: (value) {
                              _menu.updateOutlet(
                                doc.id,
                                {'isActive': value},
                              );
                            },
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 8,
                        children: [
                          OutlinedButton.icon(
                            icon: const Icon(Icons.restaurant_menu),
                            label: const Text('Manage Menu'),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ManageMenuScreen(
                                    outletId: doc.id,
                                    outletName: name,
                                  ),
                                ),
                              );
                            },
                          ),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.edit),
                            label: const Text('Edit'),
                            onPressed: () =>
                                _editOutlet(context, doc.id, data),
                          ),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('Delete'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                            ),
                            onPressed: () =>
                                _deleteOutlet(context, doc.id, name),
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

class _OutletDialog extends StatefulWidget {
  final String title;
  final String initialName;
  final String initialDescription;

  const _OutletDialog({
    required this.title,
    this.initialName = '',
    this.initialDescription = '',
  });

  @override
  State<_OutletDialog> createState() => _OutletDialogState();
}

class _OutletDialogState extends State<_OutletDialog> {
  late final TextEditingController _name =
      TextEditingController(text: widget.initialName);
  late final TextEditingController _description =
      TextEditingController(text: widget.initialDescription);

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  void _save() {
    if (_name.text.trim().isEmpty) return;

    Navigator.pop(context, {
      'name': _name.text,
      'description': _description.text,
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Outlet name'),
          ),
          TextField(
            controller: _description,
            decoration: const InputDecoration(labelText: 'Description'),
          ),
        ],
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