import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/dio_client.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  final _marketFormKey = GlobalKey<FormState>();
  final _marketNameController = TextEditingController();
  final _marketLocationController = TextEditingController();
  final _marketDayController = TextEditingController(text: 'Sunday');

  final _announcementFormKey = GlobalKey<FormState>();
  final _annTitleController = TextEditingController();
  final _annBodyController = TextEditingController();

  Map<String, dynamic>? _overview;
  List<Map<String, dynamic>> _markets = const [];
  List<Map<String, dynamic>> _pendingStalls = const [];
  List<Map<String, dynamic>> _users = const [];
  List<Map<String, dynamic>> _feedbackItems = const [];
  List<Map<String, dynamic>> _announcements = const [];

  bool _isLoading = false;
  String? _statusMessage;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void dispose() {
    _marketNameController.dispose();
    _marketLocationController.dispose();
    _marketDayController.dispose();
    _annTitleController.dispose();
    _annBodyController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    setState(() {
      _statusMessage = message;
      _isError = isError;
    });
  }

  Future<Options?> _authOptions() async {
    final token = await ref.read(tokenStorageProvider).readToken();
    if (token == null || token.isEmpty) {
      _showMessage(
        'Sign in with an administrator account to access admin APIs.',
        isError: true,
      );
      return null;
    }
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  Future<void> _loadAll() async {
    final options = await _authOptions();
    if (options == null) return;

    setState(() => _isLoading = true);
    try {
      final dio = ref.read(dioProvider);
      final overviewResp = await dio.get<Map<String, dynamic>>(
        '/admin/overview',
        options: options,
      );
      final marketsResp = await dio.get<List<dynamic>>(
        '/admin/markets',
        options: options,
      );
      final stallsResp = await dio.get<List<dynamic>>(
        '/admin/approvals/stalls',
        options: options,
      );
      final usersResp = await dio.get<List<dynamic>>(
        '/admin/users',
        options: options,
      );
      final feedbackResp = await dio.get<List<dynamic>>(
        '/feedback',
        options: options,
      );
      final annResp = await dio.get<List<dynamic>>(
        '/announcements',
        queryParameters: {'active_only': false},
      );

      if (!mounted) return;
      setState(() {
        _overview = overviewResp.data;
        _markets = (marketsResp.data ?? const []).cast<Map<String, dynamic>>();
        _pendingStalls =
            (stallsResp.data ?? const []).cast<Map<String, dynamic>>();
        _users = (usersResp.data ?? const []).cast<Map<String, dynamic>>();
        _feedbackItems =
            (feedbackResp.data ?? const []).cast<Map<String, dynamic>>();
        _announcements =
            (annResp.data ?? const []).cast<Map<String, dynamic>>();
      });
    } on DioException catch (err) {
      final detail = err.response?.data is Map<String, dynamic>
          ? (err.response!.data as Map<String, dynamic>)['detail']?.toString()
          : null;
      _showMessage(
        detail ?? 'Failed to load admin dashboard. Check API & role.',
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _createMarket() async {
    if (!(_marketFormKey.currentState?.validate() ?? false)) return;
    final options = await _authOptions();
    if (options == null) return;

    try {
      await ref.read(dioProvider).post<Map<String, dynamic>>(
            '/admin/markets',
            options: options,
            data: {
              'name': _marketNameController.text.trim(),
              'location': _marketLocationController.text.trim(),
              'day_of_week': _marketDayController.text.trim(),
              'stall_count': 0,
              'is_open': true,
            },
          );
      _marketNameController.clear();
      _marketLocationController.clear();
      _showMessage('Market created.');
      await _loadAll();
    } on DioException catch (err) {
      _showMessage(
        _extractError(err, 'Failed to create market.'),
        isError: true,
      );
    }
  }

  Future<void> _decideStall(int stallId, {required bool approve}) async {
    final options = await _authOptions();
    if (options == null) return;

    try {
      final action = approve ? 'approve' : 'reject';
      await ref.read(dioProvider).post<Map<String, dynamic>>(
            '/admin/approvals/stalls/$stallId/$action',
            options: options,
            data: {
              'note': approve
                  ? 'Approved by administrator'
                  : 'Rejected by administrator',
            },
          );
      _showMessage(approve ? 'Stall approved.' : 'Stall rejected.');
      await _loadAll();
    } on DioException catch (err) {
      _showMessage(
        _extractError(err, 'Failed to update stall approval.'),
        isError: true,
      );
    }
  }

  Future<void> _approveShopkeeper(int userId) async {
    final options = await _authOptions();
    if (options == null) return;

    try {
      await ref.read(dioProvider).post<Map<String, dynamic>>(
            '/admin/users/$userId/approve-shopkeeper',
            options: options,
          );
      _showMessage('User approved as shopkeeper.');
      await _loadAll();
    } on DioException catch (err) {
      _showMessage(
        _extractError(err, 'Failed to approve shopkeeper.'),
        isError: true,
      );
    }
  }

  Future<void> _resolveFeedback(int feedbackId) async {
    final options = await _authOptions();
    if (options == null) return;

    try {
      await ref.read(dioProvider).patch<Map<String, dynamic>>(
            '/feedback/$feedbackId/status',
            options: options,
            data: {
              'status': 'resolved',
              'resolution_note': 'Reviewed by administrator',
            },
          );
      _showMessage('Report marked resolved.');
      await _loadAll();
    } on DioException catch (err) {
      _showMessage(
        _extractError(err, 'Failed to resolve report.'),
        isError: true,
      );
    }
  }

  Future<void> _publishAnnouncement() async {
    if (!(_announcementFormKey.currentState?.validate() ?? false)) return;
    final options = await _authOptions();
    if (options == null) return;

    try {
      await ref.read(dioProvider).post<Map<String, dynamic>>(
            '/announcements',
            options: options,
            data: {
              'title': _annTitleController.text.trim(),
              'body': _annBodyController.text.trim(),
              'is_active': true,
            },
          );
      _annTitleController.clear();
      _annBodyController.clear();
      _showMessage('Announcement published.');
      await _loadAll();
    } on DioException catch (err) {
      _showMessage(
        _extractError(err, 'Failed to publish announcement.'),
        isError: true,
      );
    }
  }

  String _extractError(DioException err, String fallback) {
    final data = err.response?.data;
    if (data is Map<String, dynamic> && data['detail'] is String) {
      return data['detail'] as String;
    }
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Dashboard'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Refresh',
              onPressed: _loadAll,
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(icon: Icon(Icons.dashboard_outlined), text: 'Markets'),
              Tab(icon: Icon(Icons.verified_outlined), text: 'Stalls'),
              Tab(icon: Icon(Icons.people_outline), text: 'Users'),
              Tab(icon: Icon(Icons.campaign_outlined), text: 'Feedback'),
            ],
          ),
        ),
        body: Column(
          children: [
            if (_statusMessage != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Container(
                  width: double.infinity,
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
              ),
            if (_isLoading) const LinearProgressIndicator(),
            Expanded(
              child: TabBarView(
                children: [
                  // Tab 1: Overview & Market Management
                  ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (_overview != null) ...[
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _StatChip(
                              label: 'Users',
                              value: '${_overview!['total_users'] ?? 0}',
                            ),
                            _StatChip(
                              label: 'Markets',
                              value: '${_overview!['total_markets'] ?? 0}',
                            ),
                            _StatChip(
                              label: 'Pending stalls',
                              value: '${_overview!['pending_stalls'] ?? 0}',
                            ),
                            _StatChip(
                              label: 'Open reports',
                              value: '${_overview!['open_reports'] ?? 0}',
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Form(
                            key: _marketFormKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Create Market',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 10),
                                TextFormField(
                                  controller: _marketNameController,
                                  decoration: const InputDecoration(
                                    labelText: 'Market name',
                                    border: OutlineInputBorder(),
                                  ),
                                  validator: (v) => (v?.trim() ?? '').isEmpty
                                      ? 'Required'
                                      : null,
                                ),
                                const SizedBox(height: 10),
                                TextFormField(
                                  controller: _marketLocationController,
                                  decoration: const InputDecoration(
                                    labelText: 'Location / Address',
                                    border: OutlineInputBorder(),
                                  ),
                                  validator: (v) => (v?.trim() ?? '').isEmpty
                                      ? 'Required'
                                      : null,
                                ),
                                const SizedBox(height: 10),
                                TextFormField(
                                  controller: _marketDayController,
                                  decoration: const InputDecoration(
                                    labelText: 'Operating day',
                                    border: OutlineInputBorder(),
                                  ),
                                  validator: (v) => (v?.trim() ?? '').isEmpty
                                      ? 'Required'
                                      : null,
                                ),
                                const SizedBox(height: 12),
                                FilledButton.icon(
                                  onPressed: _createMarket,
                                  icon: const Icon(Icons.add_business_outlined),
                                  label: const Text('Add market'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      ..._markets.map(
                        (m) => Card(
                          child: ListTile(
                            title: Text((m['name'] as String?) ?? ''),
                            subtitle: Text(
                              '${m['location'] ?? ''} • ${m['day_of_week'] ?? ''}',
                            ),
                            trailing: Chip(
                              label: Text(
                                (m['is_open'] as bool? ?? true)
                                    ? 'Open'
                                    : 'Closed',
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Tab 2: Pending Stall Verifications
                  ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (_pendingStalls.isEmpty)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(18),
                            child: Text('No pending stall approvals.'),
                          ),
                        )
                      else
                        ..._pendingStalls.map(
                          (stall) => Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Chip(
                                        label: Text(
                                          (stall['number'] as String?) ?? '',
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          (stall['name'] as String?) ?? '',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text((stall['category'] as String?) ?? ''),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      OutlinedButton(
                                        onPressed: () => _decideStall(
                                          stall['id'] as int,
                                          approve: false,
                                        ),
                                        child: const Text('Reject'),
                                      ),
                                      const SizedBox(width: 8),
                                      FilledButton(
                                        onPressed: () => _decideStall(
                                          stall['id'] as int,
                                          approve: true,
                                        ),
                                        child: const Text('Approve'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),

                  // Tab 3: Users & Shopkeeper Approvals
                  ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (_users.isEmpty)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(18),
                            child: Text('No users loaded yet.'),
                          ),
                        )
                      else
                        ..._users.map((user) {
                          final role = (user['role'] as String?) ?? 'customer';
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                child: Text(
                                  ((user['name'] as String?) ?? '?')
                                      .substring(0, 1)
                                      .toUpperCase(),
                                ),
                              ),
                              title: Text((user['name'] as String?) ?? ''),
                              subtitle: Text(
                                '${user['email'] ?? ''} • $role',
                              ),
                              trailing: role == 'customer'
                                  ? TextButton(
                                      onPressed: () => _approveShopkeeper(
                                        user['id'] as int,
                                      ),
                                      child: const Text('Approve'),
                                    )
                                  : Chip(label: Text(role)),
                            ),
                          );
                        }),
                    ],
                  ),

                  // Tab 4: Feedback Moderation & Announcements
                  ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Form(
                            key: _announcementFormKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Publish Announcement',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 10),
                                TextFormField(
                                  controller: _annTitleController,
                                  decoration: const InputDecoration(
                                    labelText: 'Title',
                                    border: OutlineInputBorder(),
                                  ),
                                  validator: (v) => (v?.trim() ?? '').isEmpty
                                      ? 'Required'
                                      : null,
                                ),
                                const SizedBox(height: 10),
                                TextFormField(
                                  controller: _annBodyController,
                                  maxLines: 3,
                                  decoration: const InputDecoration(
                                    labelText: 'Message',
                                    border: OutlineInputBorder(),
                                  ),
                                  validator: (v) => (v?.trim() ?? '').isEmpty
                                      ? 'Required'
                                      : null,
                                ),
                                const SizedBox(height: 12),
                                FilledButton.icon(
                                  onPressed: _publishAnnouncement,
                                  icon: const Icon(Icons.campaign_outlined),
                                  label: const Text('Publish'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Customer Feedback & Reports (${_feedbackItems.length})',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      ..._feedbackItems.map((item) {
                        final status = (item['status'] as String?) ?? 'open';
                        return Card(
                          child: ListTile(
                            title: Text(
                              (item['feedback_type'] as String?) ?? 'feedback',
                            ),
                            subtitle: Text((item['comment'] as String?) ?? ''),
                            trailing: status == 'open'
                                ? TextButton(
                                    onPressed: () =>
                                        _resolveFeedback(item['id'] as int),
                                    child: const Text('Resolve'),
                                  )
                                : Chip(label: Text(status)),
                          ),
                        );
                      }),
                      const SizedBox(height: 16),
                      Text(
                        'Announcements (${_announcements.length})',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      ..._announcements.map(
                        (a) => Card(
                          child: ListTile(
                            leading: const Icon(Icons.campaign_outlined),
                            title: Text((a['title'] as String?) ?? ''),
                            subtitle: Text((a['body'] as String?) ?? ''),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text('$label: $value'),
    );
  }
}
