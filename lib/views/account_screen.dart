import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../viewmodels/food_to_go_viewmodel.dart';
import 'settings_screen.dart';

class AccountScreen extends StatefulWidget {
  final FoodToGoViewModel viewModel;

  const AccountScreen({
    super.key,
    required this.viewModel,
  });

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _usernameController = TextEditingController();
  final _contactController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  File? _selectedPicture;

  bool _saving = false;
  bool _controllersLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_controllersLoaded) {
      final profile = widget.viewModel.profile;

      _usernameController.text = profile?.displayName ?? '';
      _contactController.text = profile?.contactNumber ?? '';

      _controllersLoaded = true;
    }
  }

  Future<void> _choosePicture() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 900,
      );

      if (image == null || !mounted) return;

      setState(() {
        _selectedPicture = File(image.path);
      });
    } catch (e) {
      _showMessage('Unable to open the gallery: $e');
    }
  }

  Future<void> _saveAccount() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      await widget.viewModel.updateAccount(
        username: _usernameController.text,
        contactNumber: _contactController.text,
        newProfilePicture: _selectedPicture,
      );

      if (!mounted) return;

      setState(() {
        _selectedPicture = null;
      });

      _showMessage('Account information updated.');
    } catch (e) {
      _showMessage('Unable to update account: $e');
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _contactController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MY ACCOUNT'),
      ),
      body: AnimatedBuilder(
        animation: widget.viewModel,
        builder: (context, child) {
          final profile = widget.viewModel.profile;
          final photoPath = profile?.photoUrl ?? '';

          ImageProvider<Object>? profileImage;

          if (_selectedPicture != null) {
            profileImage = FileImage(_selectedPicture!);
          } else if (photoPath.isNotEmpty) {
            final savedFile = File(photoPath);

            if (savedFile.existsSync()) {
              profileImage = FileImage(savedFile);
            }
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: Column(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 58,
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                          backgroundImage: profileImage,
                          child: profileImage == null
                              ? const Icon(
                                  Icons.person,
                                  size: 62,
                                )
                              : null,
                        ),

                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Material(
                            color: Theme.of(context)
                                .colorScheme
                                .primary,
                            shape: const CircleBorder(),
                            child: IconButton(
                              tooltip: 'Choose profile picture',
                              onPressed:
                                  _saving ? null : _choosePicture,
                              icon: Icon(
                                Icons.camera_alt,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Text(
                      profile?.email ?? '',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),

                    const SizedBox(height: 4),

                    const Text(
                      'Tap the camera icon to choose from Gallery.',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _usernameController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Username',
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return 'Username is required.';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _contactController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Contact Number',
                        hintText: 'Enter numbers only',
                        prefixIcon: Icon(Icons.phone_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final number = value?.trim() ?? '';

                        if (number.isEmpty) return null;

                        if (!RegExp(r'^\d+$').hasMatch(number)) {
                          return 'Use numbers only.';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 22),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _saving ? null : _saveAccount,
                        icon: _saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          _saving ? 'Saving...' : 'Save Changes',
                        ),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.all(15),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              const Divider(),

              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: const Text('Settings'),
                subtitle: const Text(
                  'Appearance and application information',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SettingsScreen(
                        viewModel: widget.viewModel,
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}