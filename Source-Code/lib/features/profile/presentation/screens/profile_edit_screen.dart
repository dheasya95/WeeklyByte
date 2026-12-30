import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/dio_client.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class ProfileEditScreen extends ConsumerStatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  ConsumerState<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends ConsumerState<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _bioController = TextEditingController();
  final _avatarController = TextEditingController();

  bool _isSaving = false;
  String? _statusMessage;
  bool _isError = false;

  static final _phoneRegex = RegExp(r'^\+?[0-9\s\-()]{7,20}$');

  @override
  void initState() {
    super.initState();
    final user = ref.read(authStateProvider);
    if (user != null) {
      _nameController.text = user.name;
      _phoneController.text = user.phoneNumber ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    _avatarController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSaving = true;
      _statusMessage = null;
      _isError = false;
    });

    try {
      final token = await ref.read(tokenStorageProvider).readToken();
      if (token == null || token.isEmpty) {
        setState(() {
          _isError = true;
          _statusMessage = 'Sign in first to save profile changes to the API.';
        });
        return;
      }

      final dio = ref.read(dioProvider);
      final headers = {'Authorization': 'Bearer $token'};

      await dio.patch<Map<String, dynamic>>(
        '/profile',
        options: Options(headers: headers),
        data: {
          'name': _nameController.text.trim(),
          'bio': _bioController.text.trim().isEmpty
              ? null
              : _bioController.text.trim(),
          'avatar_url': _avatarController.text.trim().isEmpty
              ? null
              : _avatarController.text.trim(),
        },
      );

      final phone = _phoneController.text.trim();
      if (phone.isNotEmpty) {
        await dio.put<Map<String, dynamic>>(
          '/profile/phone',
          options: Options(headers: headers),
          data: {'phone_number': phone},
        );
      }

      await ref.read(authStateProvider.notifier).restoreSession();
      if (!mounted) return;
      setState(() {
        _isError = false;
        _statusMessage = 'Profile updated successfully.';
      });
    } on DioException catch (err) {
      final detail = err.response?.data is Map<String, dynamic>
          ? (err.response!.data as Map<String, dynamic>)['detail']?.toString()
          : null;
      if (!mounted) return;
      setState(() {
        _isError = true;
        _statusMessage =
            detail ?? 'Could not reach the WeeklyByte API. Try again later.';
      });
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: colors.primaryContainer,
                child: Icon(
                  Icons.person_outline,
                  color: colors.onPrimaryContainer,
                ),
              ),
              title: Text(user?.name ?? 'Guest user'),
              subtitle: Text(
                user != null
                    ? '${user.email} • Role: ${user.role}'
                    : 'Sign in to sync your account info',
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_statusMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _isError
                    ? colors.errorContainer
                    : colors.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _statusMessage!,
                style: TextStyle(
                  color: _isError
                      ? colors.onErrorContainer
                      : colors.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    prefixIcon: Icon(Icons.badge_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if ((value?.trim() ?? '').isEmpty) {
                      return 'Name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone number (optional)',
                    hintText: '+1 555 010 2020',
                    prefixIcon: Icon(Icons.phone_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final cleaned = value?.trim() ?? '';
                    if (cleaned.isEmpty) return null;
                    if (!_phoneRegex.hasMatch(cleaned)) {
                      return 'Enter a valid phone number (7–20 digits)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _bioController,
                  maxLines: 3,
                  maxLength: 500,
                  decoration: const InputDecoration(
                    labelText: 'Bio (optional)',
                    prefixIcon: Icon(Icons.info_outline),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _avatarController,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Avatar URL (optional)',
                    hintText: 'https://...',
                    prefixIcon: Icon(Icons.image_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final cleaned = value?.trim() ?? '';
                    if (cleaned.isEmpty) return null;
                    if (!cleaned.startsWith('http://') &&
                        !cleaned.startsWith('https://')) {
                      return 'URL must start with http:// or https://';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _isSaving ? null : _saveProfile,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(_isSaving ? 'Saving...' : 'Save changes'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
