import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/widgets/demo_data_banner.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class _ShopkeeperStallSummary {
  const _ShopkeeperStallSummary({
    required this.id,
    required this.name,
    required this.number,
    required this.category,
    required this.status,
    this.note,
  });

  final int id;
  final String name;
  final String number;
  final String category;
  final String status;
  final String? note;

  factory _ShopkeeperStallSummary.fromJson(Map<String, dynamic> json) {
    return _ShopkeeperStallSummary(
      id: (json['id'] as int?) ?? 0,
      name: (json['name'] as String?) ?? '',
      number: (json['number'] as String?) ?? '',
      category: (json['category'] as String?) ?? '',
      status: (json['verification_status'] as String?) ?? 'pending',
      note: json['verification_note'] as String?,
    );
  }
}

class _ShopkeeperProductItem {
  const _ShopkeeperProductItem({
    required this.id,
    required this.stallId,
    required this.name,
    required this.price,
    required this.unit,
    required this.isAvailable,
  });

  final int id;
  final int stallId;
  final String name;
  final String price;
  final String unit;
  final bool isAvailable;

  factory _ShopkeeperProductItem.fromJson(Map<String, dynamic> json) {
    return _ShopkeeperProductItem(
      id: (json['id'] as int?) ?? 0,
      stallId: (json['stall_id'] as int?) ?? 0,
      name: (json['name'] as String?) ?? '',
      price: json['price']?.toString() ?? '0.00',
      unit: (json['unit'] as String?) ?? 'item',
      isAvailable: (json['is_available'] as bool?) ?? true,
    );
  }

  _ShopkeeperProductItem copyWith({bool? isAvailable}) => _ShopkeeperProductItem(
        id: id,
        stallId: stallId,
        name: name,
        price: price,
        unit: unit,
        isAvailable: isAvailable ?? this.isAvailable,
      );
}

class ShopkeeperDashboardScreen extends ConsumerStatefulWidget {
  const ShopkeeperDashboardScreen({super.key});

  @override
  ConsumerState<ShopkeeperDashboardScreen> createState() =>
      _ShopkeeperDashboardScreenState();
}

class _ShopkeeperDashboardScreenState
    extends ConsumerState<ShopkeeperDashboardScreen> {
  final _stallFormKey = GlobalKey<FormState>();
  final _marketIdController = TextEditingController(text: '1');
  final _stallNameController = TextEditingController();
  final _stallNumberController = TextEditingController();
  final _stallCategoryController = TextEditingController();

  final _productFormKey = GlobalKey<FormState>();
  final _prodStallIdController = TextEditingController(text: '1');
  final _prodNameController = TextEditingController();
  final _prodPriceController = TextEditingController();
  final _prodUnitController = TextEditingController(text: 'item');

  List<_ShopkeeperStallSummary> _stalls = const [];
  List<_ShopkeeperProductItem> _products = const [];
  bool _isLoading = false;
  String? _statusMessage;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _marketIdController.dispose();
    _stallNameController.dispose();
    _stallNumberController.dispose();
    _stallCategoryController.dispose();
    _prodStallIdController.dispose();
    _prodNameController.dispose();
    _prodPriceController.dispose();
    _prodUnitController.dispose();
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
        'Sign in with a shopkeeper or administrator account to sync changes.',
        isError: true,
      );
      return null;
    }
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final dio = ref.read(dioProvider);
      final stallsResp = await dio.get<List<dynamic>>('/stalls');
      final productsResp = await dio.get<List<dynamic>>('/products');
      if (!mounted) return;
      setState(() {
        _stalls = (stallsResp.data ?? const [])
            .map((e) => _ShopkeeperStallSummary.fromJson(e as Map<String, dynamic>))
            .toList();
        _products = (productsResp.data ?? const [])
            .map((e) => _ShopkeeperProductItem.fromJson(e as Map<String, dynamic>))
            .toList();
      });
    } on DioException {
      _showMessage(
        'Could not reach WeeklyByte API. Start FastAPI to load live records.',
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _submitStallApplication() async {
    if (!(_stallFormKey.currentState?.validate() ?? false)) return;
    final options = await _authOptions();
    if (options == null) return;

    try {
      final dio = ref.read(dioProvider);
      await dio.post<Map<String, dynamic>>(
        '/stalls',
        options: options,
        data: {
          'market_id': int.parse(_marketIdController.text.trim()),
          'name': _stallNameController.text.trim(),
          'number': _stallNumberController.text.trim(),
          'category': _stallCategoryController.text.trim(),
        },
      );
      _stallNameController.clear();
      _stallNumberController.clear();
      _stallCategoryController.clear();
      _showMessage('Stall application submitted (status: pending).');
      await _loadData();
    } on DioException catch (err) {
      final detail = err.response?.data is Map<String, dynamic>
          ? (err.response!.data as Map<String, dynamic>)['detail']?.toString()
          : null;
      _showMessage(detail ?? 'Failed to submit stall application.', isError: true);
    }
  }

  Future<void> _addProduct() async {
    if (!(_productFormKey.currentState?.validate() ?? false)) return;
    final options = await _authOptions();
    if (options == null) return;

    try {
      final dio = ref.read(dioProvider);
      await dio.post<Map<String, dynamic>>(
        '/products',
        options: options,
        data: {
          'stall_id': int.parse(_prodStallIdController.text.trim()),
          'name': _prodNameController.text.trim(),
          'price': _prodPriceController.text.trim(),
          'unit': _prodUnitController.text.trim(),
          'is_available': true,
        },
      );
      _prodNameController.clear();
      _prodPriceController.clear();
      _showMessage('Product added successfully.');
      await _loadData();
    } on DioException catch (err) {
      final detail = err.response?.data is Map<String, dynamic>
          ? (err.response!.data as Map<String, dynamic>)['detail']?.toString()
          : null;
      _showMessage(detail ?? 'Failed to add product.', isError: true);
    }
  }

  Future<void> _toggleAvailability(
    _ShopkeeperProductItem product,
    bool isAvailable,
  ) async {
    final options = await _authOptions();
    if (options == null) return;

    try {
      final dio = ref.read(dioProvider);
      await dio.patch<Map<String, dynamic>>(
        '/products/${product.id}/availability',
        options: options,
        data: {'is_available': isAvailable},
      );
      if (!mounted) return;
      setState(() {
        _products = _products
            .map((p) =>
                p.id == product.id ? p.copyWith(isAvailable: isAvailable) : p)
            .toList();
      });
    } on DioException catch (err) {
      final detail = err.response?.data is Map<String, dynamic>
          ? (err.response!.data as Map<String, dynamic>)['detail']?.toString()
          : null;
      _showMessage(
        detail ?? 'Failed to update product availability.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final pendingCount = _stalls.where((s) => s.status == 'pending').length;
    final verifiedCount = _stalls.where((s) => s.status == 'verified').length;
    final rejectedCount = _stalls.where((s) => s.status == 'rejected').length;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Shopkeeper Dashboard'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Refresh',
              onPressed: _loadData,
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.fact_check_outlined), text: 'Approvals'),
              Tab(icon: Icon(Icons.storefront_outlined), text: 'Apply Stall'),
              Tab(icon: Icon(Icons.inventory_2_outlined), text: 'Products'),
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
            Expanded(
              child: TabBarView(
                children: [
                  // Tab 1: Approval tracking
                  ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      const DemoDataBanner(
                        message:
                            'Live approval statuses load from /api/v1/stalls when FastAPI is running.',
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _MetricCard(
                              label: 'Pending',
                              value: '$pendingCount',
                              color: colors.tertiaryContainer,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _MetricCard(
                              label: 'Verified',
                              value: '$verifiedCount',
                              color: colors.primaryContainer,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _MetricCard(
                              label: 'Rejected',
                              value: '$rejectedCount',
                              color: colors.errorContainer,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      if (_isLoading)
                        const Center(child: CircularProgressIndicator())
                      else if (_stalls.isEmpty)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(18),
                            child: Text('No stall applications found yet.'),
                          ),
                        )
                      else
                        ..._stalls.map(
                          (stall) => Card(
                            child: ListTile(
                              leading: Chip(label: Text(stall.number)),
                              title: Text(stall.name),
                              subtitle: Text(
                                stall.note != null && stall.note!.isNotEmpty
                                    ? '${stall.category} • ${stall.note}'
                                    : stall.category,
                              ),
                              trailing: Chip(label: Text(stall.status)),
                            ),
                          ),
                        ),
                    ],
                  ),

                  // Tab 2: Stall application form
                  ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Form(
                        key: _stallFormKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Apply for a Stall',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _marketIdController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Market ID',
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) =>
                                  int.tryParse(v?.trim() ?? '') == null
                                      ? 'Enter a valid numeric Market ID'
                                      : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _stallNameController,
                              decoration: const InputDecoration(
                                labelText: 'Shop / Stall name',
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) => (v?.trim() ?? '').isEmpty
                                  ? 'Required'
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _stallNumberController,
                              decoration: const InputDecoration(
                                labelText: 'Requested stall number',
                                hintText: 'e.g. DEMO-S10',
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) => (v?.trim() ?? '').isEmpty
                                  ? 'Required'
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _stallCategoryController,
                              decoration: const InputDecoration(
                                labelText: 'Category',
                                hintText: 'e.g. Vegetables, Fruits, Groceries',
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) => (v?.trim() ?? '').isEmpty
                                  ? 'Required'
                                  : null,
                            ),
                            const SizedBox(height: 18),
                            FilledButton.icon(
                              onPressed: _submitStallApplication,
                              icon: const Icon(Icons.send_outlined),
                              label: const Text('Submit application'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Tab 3: Products & availability management
                  ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Form(
                            key: _productFormKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Add Product',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        controller: _prodStallIdController,
                                        keyboardType: TextInputType.number,
                                        decoration: const InputDecoration(
                                          labelText: 'Stall ID',
                                          border: OutlineInputBorder(),
                                        ),
                                        validator: (v) =>
                                            int.tryParse(v?.trim() ?? '') ==
                                                    null
                                                ? 'Numeric'
                                                : null,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: TextFormField(
                                        controller: _prodUnitController,
                                        decoration: const InputDecoration(
                                          labelText: 'Unit',
                                          border: OutlineInputBorder(),
                                        ),
                                        validator: (v) =>
                                            (v?.trim() ?? '').isEmpty
                                                ? 'Required'
                                                : null,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                TextFormField(
                                  controller: _prodNameController,
                                  decoration: const InputDecoration(
                                    labelText: 'Product name',
                                    border: OutlineInputBorder(),
                                  ),
                                  validator: (v) => (v?.trim() ?? '').isEmpty
                                      ? 'Required'
                                      : null,
                                ),
                                const SizedBox(height: 10),
                                TextFormField(
                                  controller: _prodPriceController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  decoration: const InputDecoration(
                                    labelText: 'Price',
                                    hintText: 'e.g. 4.50',
                                    border: OutlineInputBorder(),
                                  ),
                                  validator: (v) {
                                    final parsed =
                                        double.tryParse(v?.trim() ?? '');
                                    if (parsed == null || parsed <= 0) {
                                      return 'Enter a positive price';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),
                                FilledButton.icon(
                                  onPressed: _addProduct,
                                  icon: const Icon(Icons.add),
                                  label: const Text('Add product'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Manage Availability',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      if (_products.isEmpty)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(18),
                            child: Text('No products loaded yet.'),
                          ),
                        )
                      else
                        ..._products.map(
                          (product) => Card(
                            child: SwitchListTile(
                              title: Text(product.name),
                              subtitle: Text(
                                '\$${product.price} / ${product.unit} • Stall #${product.stallId}',
                              ),
                              value: product.isAvailable,
                              onChanged: (value) =>
                                  _toggleAvailability(product, value),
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

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}
