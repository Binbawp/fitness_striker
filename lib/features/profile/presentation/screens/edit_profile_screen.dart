import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/profile_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() =>
      _EditProfileScreenState();
}

class _EditProfileScreenState
    extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _displayNameController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();

  DateTime? _birthDate;
  String? _sex;
  String? _activityLevel;

  bool _isLoading = false;
  bool _hasInitializedForm = false;

  @override
  void dispose() {
    _displayNameController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  // Populate the form with the existing profile information.
  void _initializeForm(
    Map<String, dynamic>? profile,
    dynamic user,
  ) {
    if (_hasInitializedForm) return;

    _displayNameController.text =
        profile?['display_name']?.toString() ??
        user?.userMetadata?['display_name']?.toString() ??
        '';

    _heightController.text =
        profile?['height_cm']?.toString() ?? '';

    _weightController.text =
        profile?['weight_kg']?.toString() ?? '';

    final birthDateValue = profile?['birth_date'];

    if (birthDateValue != null) {
      _birthDate = DateTime.tryParse(birthDateValue.toString());
    }

    _sex = profile?['sex']?.toString();
    _activityLevel = profile?['activity_level']?.toString();

    _hasInitializedForm = true;
  }

  // Select date of birth.
  Future<void> _selectBirthDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(2000, 1, 1),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
      helpText: 'Select your date of birth',
    );

    if (selectedDate != null) {
      setState(() {
        _birthDate = selectedDate;
      });
    }
  }

  // Save changes to Supabase.
  Future<void> _saveProfile(
    Map<String, dynamic>? existingProfile,
  ) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final repository = ref.read(profileRepositoryProvider);

      final displayName = _displayNameController.text.trim();
      final birthDate =
          _birthDate!.toIso8601String().split('T')[0];
      final height = double.parse(_heightController.text.trim());
      final weight = double.parse(_weightController.text.trim());

      if (existingProfile == null) {
        // Create a profile if the user doesn't have one yet.
        await repository.createMyProfile(
          displayName: displayName,
          birthDate: birthDate,
          sex: _sex!,
          heightCm: height,
          weightKg: weight,
          activityLevel: _activityLevel!,
        );
      } else {
        // Update the existing profile.
        await repository.updateMyProfile(
          displayName: displayName,
          birthDate: birthDate,
          sex: _sex!,
          heightCm: height,
          weightKg: weight,
          activityLevel: _activityLevel!,
        );
      }

      ref.invalidate(myProfileProvider);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile saved successfully!'),
        ),
      );

      context.go('/profile');
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save profile: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final profileAsync = ref.watch(myProfileProvider);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Edit Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back to Profile',
          onPressed: () => context.go('/profile'),
        ),
      ),
      body: profileAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Failed to load profile.'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  ref.invalidate(myProfileProvider);
                },
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
        data: (profile) {
          _initializeForm(profile, user);

          return Center(
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(
                scrollbars: false,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 450),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Icon(
                          Icons.edit,
                          size: 60,
                        ),

                        const SizedBox(height: 16),

                        const Text(
                          'Update Your Profile',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Update your personal information below.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),

                        const SizedBox(height: 32),

                        // Email
                        TextFormField(
                          initialValue: user?.email ?? '',
                          readOnly: true,
                          decoration: const InputDecoration(
                            labelText: 'Email Address',
                            prefixIcon: Icon(Icons.email_outlined),
                            border: OutlineInputBorder(),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Display Name
                        TextFormField(
                          controller: _displayNameController,
                          decoration: const InputDecoration(
                            labelText: 'Display Name',
                            prefixIcon: Icon(Icons.person_outline),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Please enter your display name';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        // Date of Birth
                        TextFormField(
                          readOnly: true,
                          controller: TextEditingController(
                            text: _birthDate == null
                                ? ''
                                : '${_birthDate!.day}/${_birthDate!.month}/${_birthDate!.year}',
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Date of Birth',
                            prefixIcon: Icon(Icons.calendar_today),
                            border: OutlineInputBorder(),
                          ),
                          onTap: _selectBirthDate,
                          validator: (value) {
                            if (_birthDate == null) {
                              return 'Please select your date of birth';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        // Sex
                        DropdownButtonFormField<String>(
                          initialValue: _sex,
                          decoration: const InputDecoration(
                            labelText: 'Sex',
                            prefixIcon: Icon(Icons.person_outline),
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'Male',
                              child: Text('Male'),
                            ),
                            DropdownMenuItem(
                              value: 'Female',
                              child: Text('Female'),
                            ),
                            DropdownMenuItem(
                              value: 'Other',
                              child: Text('Other'),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _sex = value;
                            });
                          },
                          validator: (value) {
                            if (value == null) {
                              return 'Please select an option';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        // Height
                        TextFormField(
                          controller: _heightController,
                          keyboardType:
                              const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Height (cm)',
                            prefixIcon: Icon(Icons.height),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final number =
                                double.tryParse(value ?? '');

                            if (number == null || number <= 0) {
                              return 'Please enter a valid height';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        // Weight
                        TextFormField(
                          controller: _weightController,
                          keyboardType:
                              const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Weight (kg)',
                            prefixIcon:
                                Icon(Icons.monitor_weight_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final number =
                                double.tryParse(value ?? '');

                            if (number == null || number <= 0) {
                              return 'Please enter a valid weight';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        // Activity Level
                        DropdownButtonFormField<String>(
                          initialValue: _activityLevel,
                          decoration: const InputDecoration(
                            labelText: 'Activity Level',
                            prefixIcon:
                                Icon(Icons.directions_run),
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'Sedentary',
                              child: Text('Sedentary'),
                            ),
                            DropdownMenuItem(
                              value: 'Lightly Active',
                              child: Text('Lightly Active'),
                            ),
                            DropdownMenuItem(
                              value: 'Moderately Active',
                              child: Text('Moderately Active'),
                            ),
                            DropdownMenuItem(
                              value: 'Very Active',
                              child: Text('Very Active'),
                            ),
                            DropdownMenuItem(
                              value: 'Extra Active',
                              child: Text('Extra Active'),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _activityLevel = value;
                            });
                          },
                          validator: (value) {
                            if (value == null) {
                              return 'Please select your activity level';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 32),

                        // Save button
                        ElevatedButton(
                          onPressed: _isLoading
                              ? null
                              : () => _saveProfile(profile),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              vertical: 16,
                            ),
                          ),
                          child: _isLoading
                              ? const CircularProgressIndicator()
                              : const Text(
                                  'Save Changes',
                                  style: TextStyle(fontSize: 16),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
