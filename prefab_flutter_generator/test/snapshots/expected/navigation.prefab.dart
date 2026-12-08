// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// PrefabGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
//
// ignore_for_file: curly_braces_in_flow_control_structures, deprecated_member_use
// **************************************************************************
// PrefabGenerator
// **************************************************************************

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prefab_flutter_widgets/prefab_flutter_widgets.dart';

import 'dart:async';
import 'navigation.dart';

class ProductApiClient {
  final Dio _dio;
  final PrefabBackend _adapter;

  ProductApiClient(this._dio, [this._adapter = const PrefabBackend()]);

  Future<PrefabPage<Product>> list(
      {String? search,
      String? sort,
      bool descending = false,
      int page = 0,
      int? pageSize}) async {
    final response = await _dio.get(
      '/products',
      queryParameters: _adapter.queryParameters(
        search: search,
        sort: sort,
        descending: descending,
        page: page,
        pageSize: pageSize,
      ),
    );
    return _adapter.parsePage(
      response.data,
      Product.fromJson,
      page: page,
      pageSize: pageSize,
    );
  }

  Future<Product> getById(int id) async {
    final response = await _dio.get('/products/${_adapter.encodeId(id)}');
    return Product.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> delete(Product product) async {
    await _dio.delete('/products/${_adapter.encodeId(product.id)}');
  }
}

class ReviewApiClient {
  final Dio _dio;
  final PrefabBackend _adapter;

  ReviewApiClient(this._dio, [this._adapter = const PrefabBackend()]);

  Future<PrefabPage<Review>> list(
      {required int productId,
      String? search,
      String? sort,
      bool descending = false,
      int page = 0,
      int? pageSize}) async {
    final response = await _dio.get(
      '/products/$productId/reviews',
      queryParameters: _adapter.queryParameters(
        search: search,
        sort: sort,
        descending: descending,
        page: page,
        pageSize: pageSize,
      ),
    );
    return _adapter.parsePage(
      response.data,
      Review.fromJson,
      page: page,
      pageSize: pageSize,
    );
  }

  Future<Review> getById(int id, {required int productId}) async {
    final response =
        await _dio.get('/products/$productId/reviews/${_adapter.encodeId(id)}');
    return Review.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> delete(Review review, {required int productId}) async {
    await _dio
        .delete('/products/$productId/reviews/${_adapter.encodeId(review.id)}');
  }
}

class AuditEntryApiClient {
  final Dio _dio;
  final PrefabBackend _adapter;

  AuditEntryApiClient(this._dio, [this._adapter = const PrefabBackend()]);

  Future<PrefabPage<AuditEntry>> list(
      {String? search,
      String? sort,
      bool descending = false,
      int page = 0,
      int? pageSize}) async {
    final response = await _dio.get(
      '/audit-entries',
      queryParameters: _adapter.queryParameters(
        search: search,
        sort: sort,
        descending: descending,
        page: page,
        pageSize: pageSize,
      ),
    );
    return _adapter.parsePage(
      response.data,
      AuditEntry.fromJson,
      page: page,
      pageSize: pageSize,
    );
  }

  Future<AuditEntry> getById(int id) async {
    final response = await _dio.get('/audit-entries/${_adapter.encodeId(id)}');
    return AuditEntry.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> delete(AuditEntry auditEntry) async {
    await _dio.delete('/audit-entries/${_adapter.encodeId(auditEntry.id)}');
  }
}

class OrderApiClient {
  final Dio _dio;
  final PrefabBackend _adapter;

  OrderApiClient(this._dio, [this._adapter = const PrefabBackend()]);

  Future<PrefabPage<Order>> list(
      {String? search,
      String? sort,
      bool descending = false,
      int page = 0,
      int? pageSize}) async {
    final response = await _dio.get(
      '/orders',
      queryParameters: _adapter.queryParameters(
        search: search,
        sort: sort,
        descending: descending,
        page: page,
        pageSize: pageSize,
      ),
    );
    return _adapter.parsePage(
      response.data,
      Order.fromJson,
      page: page,
      pageSize: pageSize,
    );
  }

  Future<Order> getById(int id) async {
    final response = await _dio.get('/orders/${_adapter.encodeId(id)}');
    return Order.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> delete(Order order) async {
    await _dio.delete('/orders/${_adapter.encodeId(order.id)}');
  }
}

final productDetailProvider = FutureProvider.autoDispose.family<Product, int>(
    (ref, id) => ref.watch(productApiClientProvider).getById(id));

final productsProvider =
    AsyncNotifierProvider.autoDispose<ProductsNotifier, PrefabPage<Product>>(
        ProductsNotifier.new);

class ProductsNotifier extends AutoDisposeAsyncNotifier<PrefabPage<Product>> {
  ProductApiClient get _client => ref.read(productApiClientProvider);

  String _search = '';
  String? _sort;
  bool _descending = false;
  int _page = 0;
  int? _pageSize;
  Timer? _searchDebounce;

  /// The search text currently applied to the list.
  String get search => _search;

  /// The field the list is sorted by, or `null`.
  String? get sort => _sort;

  /// Whether the list is sorted descending.
  bool get descending => _descending;

  /// Zero-based index of the current page.
  int get page => _page;

  @override
  Future<PrefabPage<Product>> build() {
    ref.onDispose(() => _searchDebounce?.cancel());
    return _client.list(
        search: _search,
        sort: _sort,
        descending: _descending,
        page: _page,
        pageSize: _pageSize);
  }

  Future<void> _load() async {
    state = const AsyncLoading<PrefabPage<Product>>().copyWithPrevious(state);
    state = await AsyncValue.guard(() => _client.list(
        search: _search,
        sort: _sort,
        descending: _descending,
        page: _page,
        pageSize: _pageSize));
  }

  /// Applies [query] after a short pause in typing and
  /// returns to the first page.
  void setSearch(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (query == _search) return;
      _search = query;
      _page = 0;
      _load();
    });
  }

  /// Sorts by [field] (`null` clears the sort) and reloads.
  Future<void> setSort(String? field, {bool descending = false}) {
    _sort = field;
    _descending = descending;
    _page = 0;
    return _load();
  }

  /// Loads the zero-based page [page].
  Future<void> goToPage(int page) {
    _page = page;
    return _load();
  }

  /// Changes the page size and returns to the first page.
  Future<void> setPageSize(int pageSize) {
    _pageSize = pageSize;
    _page = 0;
    return _load();
  }
}

final productApiClientProvider = Provider.autoDispose<ProductApiClient>((ref) =>
    ProductApiClient(
        ref.watch(prefabDioProvider), ref.watch(prefabBackendProvider)));

final reviewDetailProvider = FutureProvider.autoDispose
    .family<Review, (int, int)>((ref, args) => ref
        .watch(reviewApiClientProvider)
        .getById(args.$1, productId: args.$2));

final reviewsProvider = AsyncNotifierProvider.autoDispose
    .family<ReviewsNotifier, PrefabPage<Review>, int>(ReviewsNotifier.new);

class ReviewsNotifier
    extends AutoDisposeFamilyAsyncNotifier<PrefabPage<Review>, int> {
  int get productId => arg;

  ReviewApiClient get _client => ref.read(reviewApiClientProvider);

  String _search = '';
  String? _sort;
  bool _descending = false;
  int _page = 0;
  int? _pageSize;
  Timer? _searchDebounce;

  /// The search text currently applied to the list.
  String get search => _search;

  /// The field the list is sorted by, or `null`.
  String? get sort => _sort;

  /// Whether the list is sorted descending.
  bool get descending => _descending;

  /// Zero-based index of the current page.
  int get page => _page;

  @override
  Future<PrefabPage<Review>> build(int arg) {
    ref.onDispose(() => _searchDebounce?.cancel());
    return _client.list(
        productId: productId,
        search: _search,
        sort: _sort,
        descending: _descending,
        page: _page,
        pageSize: _pageSize);
  }

  Future<void> _load() async {
    state = const AsyncLoading<PrefabPage<Review>>().copyWithPrevious(state);
    state = await AsyncValue.guard(() => _client.list(
        productId: productId,
        search: _search,
        sort: _sort,
        descending: _descending,
        page: _page,
        pageSize: _pageSize));
  }

  /// Applies [query] after a short pause in typing and
  /// returns to the first page.
  void setSearch(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (query == _search) return;
      _search = query;
      _page = 0;
      _load();
    });
  }

  /// Sorts by [field] (`null` clears the sort) and reloads.
  Future<void> setSort(String? field, {bool descending = false}) {
    _sort = field;
    _descending = descending;
    _page = 0;
    return _load();
  }

  /// Loads the zero-based page [page].
  Future<void> goToPage(int page) {
    _page = page;
    return _load();
  }

  /// Changes the page size and returns to the first page.
  Future<void> setPageSize(int pageSize) {
    _pageSize = pageSize;
    _page = 0;
    return _load();
  }
}

final reviewApiClientProvider = Provider.autoDispose<ReviewApiClient>((ref) =>
    ReviewApiClient(
        ref.watch(prefabDioProvider), ref.watch(prefabBackendProvider)));

final auditEntryDetailProvider = FutureProvider.autoDispose
    .family<AuditEntry, int>(
        (ref, id) => ref.watch(auditEntryApiClientProvider).getById(id));

final auditEntrysProvider = AsyncNotifierProvider.autoDispose<
    AuditEntrysNotifier, PrefabPage<AuditEntry>>(AuditEntrysNotifier.new);

class AuditEntrysNotifier
    extends AutoDisposeAsyncNotifier<PrefabPage<AuditEntry>> {
  AuditEntryApiClient get _client => ref.read(auditEntryApiClientProvider);

  String _search = '';
  String? _sort;
  bool _descending = false;
  int _page = 0;
  int? _pageSize;
  Timer? _searchDebounce;

  /// The search text currently applied to the list.
  String get search => _search;

  /// The field the list is sorted by, or `null`.
  String? get sort => _sort;

  /// Whether the list is sorted descending.
  bool get descending => _descending;

  /// Zero-based index of the current page.
  int get page => _page;

  @override
  Future<PrefabPage<AuditEntry>> build() {
    ref.onDispose(() => _searchDebounce?.cancel());
    return _client.list(
        search: _search,
        sort: _sort,
        descending: _descending,
        page: _page,
        pageSize: _pageSize);
  }

  Future<void> _load() async {
    state =
        const AsyncLoading<PrefabPage<AuditEntry>>().copyWithPrevious(state);
    state = await AsyncValue.guard(() => _client.list(
        search: _search,
        sort: _sort,
        descending: _descending,
        page: _page,
        pageSize: _pageSize));
  }

  /// Applies [query] after a short pause in typing and
  /// returns to the first page.
  void setSearch(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (query == _search) return;
      _search = query;
      _page = 0;
      _load();
    });
  }

  /// Sorts by [field] (`null` clears the sort) and reloads.
  Future<void> setSort(String? field, {bool descending = false}) {
    _sort = field;
    _descending = descending;
    _page = 0;
    return _load();
  }

  /// Loads the zero-based page [page].
  Future<void> goToPage(int page) {
    _page = page;
    return _load();
  }

  /// Changes the page size and returns to the first page.
  Future<void> setPageSize(int pageSize) {
    _pageSize = pageSize;
    _page = 0;
    return _load();
  }
}

final auditEntryApiClientProvider = Provider.autoDispose<AuditEntryApiClient>(
    (ref) => AuditEntryApiClient(
        ref.watch(prefabDioProvider), ref.watch(prefabBackendProvider)));

final orderDetailProvider = FutureProvider.autoDispose.family<Order, int>(
    (ref, id) => ref.watch(orderApiClientProvider).getById(id));

final ordersProvider =
    AsyncNotifierProvider.autoDispose<OrdersNotifier, PrefabPage<Order>>(
        OrdersNotifier.new);

class OrdersNotifier extends AutoDisposeAsyncNotifier<PrefabPage<Order>> {
  OrderApiClient get _client => ref.read(orderApiClientProvider);

  String _search = '';
  String? _sort;
  bool _descending = false;
  int _page = 0;
  int? _pageSize;
  Timer? _searchDebounce;

  /// The search text currently applied to the list.
  String get search => _search;

  /// The field the list is sorted by, or `null`.
  String? get sort => _sort;

  /// Whether the list is sorted descending.
  bool get descending => _descending;

  /// Zero-based index of the current page.
  int get page => _page;

  @override
  Future<PrefabPage<Order>> build() {
    ref.onDispose(() => _searchDebounce?.cancel());
    return _client.list(
        search: _search,
        sort: _sort,
        descending: _descending,
        page: _page,
        pageSize: _pageSize);
  }

  Future<void> _load() async {
    state = const AsyncLoading<PrefabPage<Order>>().copyWithPrevious(state);
    state = await AsyncValue.guard(() => _client.list(
        search: _search,
        sort: _sort,
        descending: _descending,
        page: _page,
        pageSize: _pageSize));
  }

  /// Applies [query] after a short pause in typing and
  /// returns to the first page.
  void setSearch(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (query == _search) return;
      _search = query;
      _page = 0;
      _load();
    });
  }

  /// Sorts by [field] (`null` clears the sort) and reloads.
  Future<void> setSort(String? field, {bool descending = false}) {
    _sort = field;
    _descending = descending;
    _page = 0;
    return _load();
  }

  /// Loads the zero-based page [page].
  Future<void> goToPage(int page) {
    _page = page;
    return _load();
  }

  /// Changes the page size and returns to the first page.
  Future<void> setPageSize(int pageSize) {
    _pageSize = pageSize;
    _page = 0;
    return _load();
  }
}

final orderApiClientProvider = Provider.autoDispose<OrderApiClient>((ref) =>
    OrderApiClient(
        ref.watch(prefabDioProvider), ref.watch(prefabBackendProvider)));

class ProductDetailScreen extends ConsumerWidget {
  final int id;

  const ProductDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsync = ref.watch(productDetailProvider(id));
    final prefabTheme = PrefabTheme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product'),
      ),
      body: productAsync.when(
        data: (product) => ListView(
          padding: prefabTheme.detailPadding,
          children: [
            prefabTheme.detailFieldBuilder(
              context,
              'Name',
              Text(product.name.toString()),
            ),
            ListTile(
              title: const Text('Review'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/products/$id/reviews'),
            ),
          ],
        ),
        loading: () => prefabTheme.loadingBuilder(context),
        error: (error, stackTrace) =>
            ref.read(prefabBackendProvider).parseError(error).isNotFound
                ? prefabTheme.notFoundBuilder(
                    context, () => context.go('/products'))
                : prefabTheme.errorBuilder(context, error, stackTrace),
      ),
    );
  }
}

class ReviewDetailScreen extends ConsumerWidget {
  final int id;
  final int productId;

  const ReviewDetailScreen(
      {super.key, required this.id, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewAsync = ref.watch(reviewDetailProvider((id, productId)));
    final prefabTheme = PrefabTheme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Review'),
      ),
      body: reviewAsync.when(
        data: (review) => ListView(
          padding: prefabTheme.detailPadding,
          children: [
            prefabTheme.detailFieldBuilder(
              context,
              'Text',
              Text(review.text.toString()),
            ),
          ],
        ),
        loading: () => prefabTheme.loadingBuilder(context),
        error: (error, stackTrace) =>
            ref.read(prefabBackendProvider).parseError(error).isNotFound
                ? prefabTheme.notFoundBuilder(
                    context, () => context.go('/products/$productId/reviews'))
                : prefabTheme.errorBuilder(context, error, stackTrace),
      ),
    );
  }
}

class AuditEntryDetailScreen extends ConsumerWidget {
  final int id;

  const AuditEntryDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auditEntryAsync = ref.watch(auditEntryDetailProvider(id));
    final prefabTheme = PrefabTheme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Audit entry'),
      ),
      body: auditEntryAsync.when(
        data: (auditEntry) => ListView(
          padding: prefabTheme.detailPadding,
          children: [
            prefabTheme.detailFieldBuilder(
              context,
              'Message',
              Text(auditEntry.message.toString()),
            ),
          ],
        ),
        loading: () => prefabTheme.loadingBuilder(context),
        error: (error, stackTrace) =>
            ref.read(prefabBackendProvider).parseError(error).isNotFound
                ? prefabTheme.notFoundBuilder(
                    context, () => context.go('/audit-entries'))
                : prefabTheme.errorBuilder(context, error, stackTrace),
      ),
    );
  }
}

class OrderDetailScreen extends ConsumerWidget {
  final int id;

  const OrderDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderDetailProvider(id));
    final prefabTheme = PrefabTheme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order'),
      ),
      body: orderAsync.when(
        data: (order) => ListView(
          padding: prefabTheme.detailPadding,
          children: [
            prefabTheme.detailFieldBuilder(
              context,
              'Number',
              Text(order.number.toString()),
            ),
          ],
        ),
        loading: () => prefabTheme.loadingBuilder(context),
        error: (error, stackTrace) => ref
                .read(prefabBackendProvider)
                .parseError(error)
                .isNotFound
            ? prefabTheme.notFoundBuilder(context, () => context.go('/orders'))
            : prefabTheme.errorBuilder(context, error, stackTrace),
      ),
    );
  }
}

class ProductListScreen extends ConsumerWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsProvider);
    final notifier = ref.read(productsProvider.notifier);
    final prefabTheme = PrefabTheme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
      ),
      body: Column(
        children: [
          Expanded(
            child: productsAsync.when(
              skipLoadingOnReload: true,
              data: (page) => page.items.isEmpty
                  ? prefabTheme.emptyBuilder(context)
                  : ListView.builder(
                      padding: prefabTheme.listPadding,
                      itemCount: page.items.length,
                      itemBuilder: (context, index) {
                        final product = page.items[index];
                        return prefabTheme.listItemBuilder(
                          context,
                          title: Text(product.name.toString()),
                          subtitle: null,
                          trailing: null,
                          actions: const [],
                          onTap: () => context.push('/products/${product.id}'),
                        );
                      },
                    ),
              loading: () => prefabTheme.loadingBuilder(context),
              error: (error, stackTrace) =>
                  prefabTheme.errorBuilder(context, error, stackTrace),
            ),
          ),
          PrefabPaginationBar.controlled(
            page: productsAsync.valueOrNull?.page ?? 0,
            totalPages: productsAsync.valueOrNull?.totalPages ?? 0,
            onPageChanged: notifier.goToPage,
          ),
        ],
      ),
    );
  }
}

class ReviewListScreen extends ConsumerWidget {
  final int productId;

  const ReviewListScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsAsync = ref.watch(reviewsProvider(productId));
    final notifier = ref.read(reviewsProvider(productId).notifier);
    final prefabTheme = PrefabTheme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reviews'),
      ),
      body: Column(
        children: [
          Expanded(
            child: reviewsAsync.when(
              skipLoadingOnReload: true,
              data: (page) => page.items.isEmpty
                  ? prefabTheme.emptyBuilder(context)
                  : ListView.builder(
                      padding: prefabTheme.listPadding,
                      itemCount: page.items.length,
                      itemBuilder: (context, index) {
                        final review = page.items[index];
                        return prefabTheme.listItemBuilder(
                          context,
                          title: Text(review.text.toString()),
                          subtitle: null,
                          trailing: null,
                          actions: const [],
                          onTap: () => context.push(
                              '/products/$productId/reviews/${review.id}'),
                        );
                      },
                    ),
              loading: () => prefabTheme.loadingBuilder(context),
              error: (error, stackTrace) =>
                  prefabTheme.errorBuilder(context, error, stackTrace),
            ),
          ),
          PrefabPaginationBar.controlled(
            page: reviewsAsync.valueOrNull?.page ?? 0,
            totalPages: reviewsAsync.valueOrNull?.totalPages ?? 0,
            onPageChanged: notifier.goToPage,
          ),
        ],
      ),
    );
  }
}

class AuditEntryListScreen extends ConsumerWidget {
  const AuditEntryListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auditEntrysAsync = ref.watch(auditEntrysProvider);
    final notifier = ref.read(auditEntrysProvider.notifier);
    final prefabTheme = PrefabTheme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Audit entries'),
      ),
      body: Column(
        children: [
          Expanded(
            child: auditEntrysAsync.when(
              skipLoadingOnReload: true,
              data: (page) => page.items.isEmpty
                  ? prefabTheme.emptyBuilder(context)
                  : ListView.builder(
                      padding: prefabTheme.listPadding,
                      itemCount: page.items.length,
                      itemBuilder: (context, index) {
                        final auditEntry = page.items[index];
                        return prefabTheme.listItemBuilder(
                          context,
                          title: Text(auditEntry.message.toString()),
                          subtitle: null,
                          trailing: null,
                          actions: const [],
                          onTap: () =>
                              context.push('/audit-entries/${auditEntry.id}'),
                        );
                      },
                    ),
              loading: () => prefabTheme.loadingBuilder(context),
              error: (error, stackTrace) =>
                  prefabTheme.errorBuilder(context, error, stackTrace),
            ),
          ),
          PrefabPaginationBar.controlled(
            page: auditEntrysAsync.valueOrNull?.page ?? 0,
            totalPages: auditEntrysAsync.valueOrNull?.totalPages ?? 0,
            onPageChanged: notifier.goToPage,
          ),
        ],
      ),
    );
  }
}

class OrderListScreen extends ConsumerWidget {
  const OrderListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersProvider);
    final notifier = ref.read(ordersProvider.notifier);
    final prefabTheme = PrefabTheme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ordersAsync.when(
              skipLoadingOnReload: true,
              data: (page) => page.items.isEmpty
                  ? prefabTheme.emptyBuilder(context)
                  : ListView.builder(
                      padding: prefabTheme.listPadding,
                      itemCount: page.items.length,
                      itemBuilder: (context, index) {
                        final order = page.items[index];
                        return prefabTheme.listItemBuilder(
                          context,
                          title: Text(order.number.toString()),
                          subtitle: null,
                          trailing: null,
                          actions: const [],
                          onTap: () => context.push('/orders/${order.id}'),
                        );
                      },
                    ),
              loading: () => prefabTheme.loadingBuilder(context),
              error: (error, stackTrace) =>
                  prefabTheme.errorBuilder(context, error, stackTrace),
            ),
          ),
          PrefabPaginationBar.controlled(
            page: ordersAsync.valueOrNull?.page ?? 0,
            totalPages: ordersAsync.valueOrNull?.totalPages ?? 0,
            onPageChanged: notifier.goToPage,
          ),
        ],
      ),
    );
  }
}

List<RouteBase> get $navigationRoutes => [
      GoRoute(
        path: '/products',
        builder: (context, state) => const ProductListScreen(),
        routes: [
          GoRoute(
            path: ':productId',
            builder: (context, state) => int.tryParse(
                        state.pathParameters['productId']!) ==
                    null
                ? PrefabNotFoundScreen(
                    onBack: () => context.go(
                        PrefabNotFoundScreen.parentOf(state.matchedLocation)))
                : ProductDetailScreen(
                    id: int.parse(state.pathParameters['productId']!)),
            routes: [
              GoRoute(
                path: 'reviews',
                builder: (context, state) =>
                    int.tryParse(state.pathParameters['productId']!) == null
                        ? PrefabNotFoundScreen(
                            onBack: () => context.go(
                                PrefabNotFoundScreen.parentOf(
                                    state.matchedLocation)))
                        : ReviewListScreen(
                            productId:
                                int.parse(state.pathParameters['productId']!)),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => int.tryParse(
                                    state.pathParameters['productId']!) ==
                                null ||
                            int.tryParse(state.pathParameters['id']!) == null
                        ? PrefabNotFoundScreen(
                            onBack: () => context.go(
                                PrefabNotFoundScreen.parentOf(
                                    state.matchedLocation)))
                        : ReviewDetailScreen(
                            id: int.parse(state.pathParameters['id']!),
                            productId:
                                int.parse(state.pathParameters['productId']!)),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/audit-entries',
        builder: (context, state) => const AuditEntryListScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (context, state) => int.tryParse(
                        state.pathParameters['id']!) ==
                    null
                ? PrefabNotFoundScreen(
                    onBack: () => context.go(
                        PrefabNotFoundScreen.parentOf(state.matchedLocation)))
                : AuditEntryDetailScreen(
                    id: int.parse(state.pathParameters['id']!)),
          ),
        ],
      ),
      GoRoute(
        path: '/orders',
        builder: (context, state) => const OrderListScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (context, state) => int.tryParse(
                        state.pathParameters['id']!) ==
                    null
                ? PrefabNotFoundScreen(
                    onBack: () => context.go(
                        PrefabNotFoundScreen.parentOf(state.matchedLocation)))
                : OrderDetailScreen(id: int.parse(state.pathParameters['id']!)),
          ),
        ],
      ),
    ];

List<PrefabDestination> get $navigationDestinations => [
      const PrefabDestination(
        label: 'Product',
        icon: Icons.inventory_2,
        path: '/products',
        order: 1,
      ),
      const PrefabDestination(
        label: 'Order',
        icon: Icons.folder_outlined,
        path: '/orders',
      ),
    ];
