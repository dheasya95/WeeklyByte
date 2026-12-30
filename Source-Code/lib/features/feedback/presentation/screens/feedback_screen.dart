import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/dio_client.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

enum FeedbackCategory {
  general('Feedback'),
  incorrectStall('Incorrect stall'),
  missingShop('Missing shop');

  const FeedbackCategory(this.label);
  final String label;
}

class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _formKey = GlobalKey<FormState>();
  final _commentController = TextEditingController();
  final _shopNameController = TextEditingController();
  final _stallNumberController = TextEditingController();
  final _targetIdController = TextEditingController();

  FeedbackCategory _category = FeedbackCategory.general;
  int _rating = 5;
  bool _isSubmitting = false;
  String? _statusMessage;
  bool _isError = false;

  @override
  void dispose() {
    _commentController.dispose();
    _shopNameController.dispose();
    _stallNumberController.dispose();
    _targetIdController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSubmitting = true;
      _statusMessage = null;
      _isError = false;
    });

    try {
      final token = await ref.read(tokenStorageProvider).readToken();
      if (token == null || token.isEmpty) {
        setState(() {
          _isError = true;
          _statusMessage = 'Sign in first to submit feedback or reports.';
        });
        return;
      }

      final dio = ref.read(dioProvider);
      final targetId = int.tryParse(_targetIdController.text.trim()) ?? 1;
      final options = Options(headers: {'Authorization': 'Bearer $token'});

      switch (_category) {
        case FeedbackCategory.general:
          await dio.post<Map<String, dynamic>>(
            '/feedback',
            options: options,
            data: {
              'market_id': targetId,
              'rating': _rating,
              'comment': _commentController.text.trim(),
            },
          );
        case FeedbackCategory.incorrectStall:
          await dio.post<Map<String, dynamic>>(
            '/feedback/incorrect-stall',
            options: options,
            data: {
              'stall_id': targetId,
              'reported_stall_number':
                  _stallNumberController.text.trim().isEmpty
                      ? null
                      : _stallNumberController.text.trim(),
              'comment': _commentController.text.trim(),
            },
          );
        case FeedbackCategory.missingShop:
          await dio.post<Map<String, dynamic>>(
            '/feedback/missing-shop',
            options: options,
            data: {
              'market_id': targetId,
              'reported_shop_name': _shopNameController.text.trim(),
              'reported_stall_number':
                  _stallNumberController.text.trim().isEmpty
                      ? null
                      : _stallNumberController.text.trim(),
              'comment': _commentController.text.trim(),
            },
          );
      }

      if (!mounted) return;
      _commentController.clear();
      _shopNameController.clear();
      _stallNumberController.clear();
      setState(() {
        _isError = false;
        _statusMessage = 'Thank you! Your submission has been received.';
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
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Feedback & Reports')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<FeedbackCategory>(
            segments: FeedbackCategory.values
                .map(
                  (c) => ButtonSegment(
                    value: c,
                    label: Text(c.label),
                  ),
                )
                .toList(),
            selected: {_category},
            onSelectionChanged: (selection) =>
                setState(() => _category = selection.first),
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
                  controller: _targetIdController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: _category == FeedbackCategory.incorrectStall
                        ? 'Stall ID'
                        : 'Market ID',
                    hintText: 'e.g. 1',
                    prefixIcon: const Icon(Icons.tag_outlined),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (int.tryParse(value?.trim() ?? '') == null) {
                      return 'Enter a valid numeric ID';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                if (_category == FeedbackCategory.general) ...[
                  Text(
                    'Rating: $_rating / 5',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: List.generate(5, (index) {
                      final star = index + 1;
                      return IconButton(
                        icon: Icon(
                          star <= _rating
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: Colors.amber,
                          size: 32,
                        ),
                        onPressed: () => setState(() => _rating = star),
                      );
                    }),
                  ),
                  const SizedBox(height: 10),
                ],
                if (_category == FeedbackCategory.missingShop) ...[
                  TextFormField(
                    controller: _shopNameController,
                    decoration: const InputDecoration(
                      labelText: 'Shop name',
                      prefixIcon: Icon(Icons.storefront_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if ((value?.trim() ?? '').isEmpty) {
                        return 'Shop name is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                ],
                if (_category != FeedbackCategory.general) ...[
                  TextFormField(
                    controller: _stallNumberController,
                    decoration: const InputDecoration(
                      labelText: 'Stall number (optional)',
                      hintText: 'e.g. DEMO-A01',
                      prefixIcon: Icon(Icons.confirmation_number_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                TextFormField(
                  controller: _commentController,
                  maxLines: 4,
                  maxLength: 1000,
                  decoration: const InputDecoration(
                    labelText: 'Details / comments',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final cleaned = value?.trim() ?? '';
                    if (_category == FeedbackCategory.incorrectStall &&
                        cleaned.length < 5) {
                      return 'Please describe what is incorrect (min 5 chars)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: _isSubmitting ? null : _submit,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_outlined),
                  label: Text(_isSubmitting ? 'Submitting...' : 'Submit'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
