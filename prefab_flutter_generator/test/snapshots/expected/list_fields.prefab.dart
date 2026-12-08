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
import 'list_fields.dart';

class CampaignApiClient {
  final Dio _dio;
  final PrefabBackend _adapter;

  CampaignApiClient(this._dio, [this._adapter = const PrefabBackend()]);

  Future<PrefabPage<Campaign>> list(
      {String? search,
      String? sort,
      bool descending = false,
      int page = 0,
      int? pageSize}) async {
    final response = await _dio.get(
      '/campaigns',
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
      Campaign.fromJson,
      page: page,
      pageSize: pageSize,
    );
  }

  Future<Campaign> getById(int id) async {
    final response = await _dio.get('/campaigns/${_adapter.encodeId(id)}');
    return Campaign.fromJson(response.data as Map<String, dynamic>);
  }

  Future<Campaign> create(Campaign campaign) async {
    final response = await _dio.post('/campaigns', data: _createBody(campaign));
    return Campaign.fromJson(response.data as Map<String, dynamic>);
  }

  /// Only the fields of the create form (and the parent id).
  Map<String, dynamic> _createBody(Campaign campaign) => {
        for (final e in campaign.toJson().entries)
          if (const <String>{
            'name',
            'tags',
            'keywords',
            'channels',
            'fallbacks'
          }.contains(e.key))
            e.key: e.value,
      };

  Future<Campaign> update(Campaign campaign) async {
    final response = await _dio.put(
        '/campaigns/${_adapter.encodeId(campaign.id)}',
        data: campaign.toJson());
    return Campaign.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> delete(Campaign campaign) async {
    await _dio.delete('/campaigns/${_adapter.encodeId(campaign.id)}');
  }
}

final campaignDetailProvider = FutureProvider.autoDispose.family<Campaign, int>(
    (ref, id) => ref.watch(campaignApiClientProvider).getById(id));

final campaignsProvider =
    AsyncNotifierProvider.autoDispose<CampaignsNotifier, PrefabPage<Campaign>>(
        CampaignsNotifier.new);

class CampaignsNotifier extends AutoDisposeAsyncNotifier<PrefabPage<Campaign>> {
  CampaignApiClient get _client => ref.read(campaignApiClientProvider);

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
  Future<PrefabPage<Campaign>> build() {
    ref.onDispose(() => _searchDebounce?.cancel());
    return _client.list(
        search: _search,
        sort: _sort,
        descending: _descending,
        page: _page,
        pageSize: _pageSize);
  }

  Future<void> _load() async {
    state = const AsyncLoading<PrefabPage<Campaign>>().copyWithPrevious(state);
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

  Future<void> create(Campaign campaign) async {
    await _client.create(campaign);
    await _load();
  }

  Future<void> updateEntity(Campaign campaign) async {
    await _client.update(campaign);
    ref.invalidate(campaignDetailProvider(campaign.id!));
    await _load();
  }
}

final campaignApiClientProvider = Provider.autoDispose<CampaignApiClient>(
    (ref) => CampaignApiClient(
        ref.watch(prefabDioProvider), ref.watch(prefabBackendProvider)));

class CampaignDetailScreen extends ConsumerWidget {
  final int id;

  const CampaignDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campaignAsync = ref.watch(campaignDetailProvider(id));
    final prefabTheme = PrefabTheme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Campaign'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit',
            onPressed: () => context.push('/campaigns/$id/edit'),
          ),
        ],
      ),
      body: campaignAsync.when(
        data: (campaign) => ListView(
          padding: prefabTheme.detailPadding,
          children: [
            prefabTheme.detailFieldBuilder(
              context,
              'Name',
              Text(campaign.name.toString()),
            ),
            prefabTheme.detailFieldBuilder(
              context,
              'Tags',
              PrefabChipList(values: campaign.tags),
            ),
            prefabTheme.detailFieldBuilder(
              context,
              'Keywords',
              PrefabChipList(values: campaign.keywords),
            ),
            prefabTheme.detailFieldBuilder(
              context,
              'Channels',
              PrefabChipList(values: campaign.channels?.map((e) => e.name)),
            ),
            prefabTheme.detailFieldBuilder(
              context,
              'Fallbacks',
              PrefabChipList(values: campaign.fallbacks.map((e) => e.name)),
            ),
            prefabTheme.detailFieldBuilder(
              context,
              'Weights',
              PrefabChipList(
                  values: campaign.weights?.map((e) => e.toString())),
            ),
          ],
        ),
        loading: () => prefabTheme.loadingBuilder(context),
        error: (error, stackTrace) =>
            ref.read(prefabBackendProvider).parseError(error).isNotFound
                ? prefabTheme.notFoundBuilder(
                    context, () => context.go('/campaigns'))
                : prefabTheme.errorBuilder(context, error, stackTrace),
      ),
    );
  }
}

class CampaignListScreen extends ConsumerWidget {
  const CampaignListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campaignsAsync = ref.watch(campaignsProvider);
    final notifier = ref.read(campaignsProvider.notifier);
    final prefabTheme = PrefabTheme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Campaigns'),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Create Campaign',
        onPressed: () async {
          await context.push('/campaigns/create');
          ref.invalidate(campaignsProvider);
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Expanded(
            child: campaignsAsync.when(
              skipLoadingOnReload: true,
              data: (page) => page.items.isEmpty
                  ? prefabTheme.emptyBuilder(context)
                  : ListView.builder(
                      padding: prefabTheme.listPadding,
                      itemCount: page.items.length,
                      itemBuilder: (context, index) {
                        final campaign = page.items[index];
                        return prefabTheme.listItemBuilder(
                          context,
                          title: Text(campaign.name.toString()),
                          subtitle: null,
                          trailing: null,
                          actions: const [],
                          onTap: () =>
                              context.push('/campaigns/${campaign.id}'),
                        );
                      },
                    ),
              loading: () => prefabTheme.loadingBuilder(context),
              error: (error, stackTrace) =>
                  prefabTheme.errorBuilder(context, error, stackTrace),
            ),
          ),
          PrefabPaginationBar.controlled(
            page: campaignsAsync.valueOrNull?.page ?? 0,
            totalPages: campaignsAsync.valueOrNull?.totalPages ?? 0,
            onPageChanged: notifier.goToPage,
          ),
        ],
      ),
    );
  }
}

class CampaignCreateScreen extends ConsumerStatefulWidget {
  const CampaignCreateScreen({super.key});

  @override
  ConsumerState<CampaignCreateScreen> createState() =>
      _CampaignCreateScreenState();
}

class _CampaignCreateScreenState extends ConsumerState<CampaignCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;
  final _formErrors = PrefabFormErrors();
  final _nameController = TextEditingController();
  List<String> _tagsValue = [];
  List<String> _keywordsValue = [];
  List<Channel> _channelsValue = [];
  List<Channel> _fallbacksValue = [];

  @override
  void dispose() {
    _formErrors.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    _formErrors.clear();
    setState(() => _saving = true);
    // Keep the (auto-dispose) provider alive while the request runs.
    final subscription = ref.listenManual(campaignsProvider, (_, __) {});
    try {
      final entity = Campaign(
        name: _nameController.text,
        tags: _tagsValue.isEmpty ? null : _tagsValue,
        keywords: _keywordsValue,
        channels: _channelsValue.isEmpty ? null : _channelsValue,
        fallbacks: _fallbacksValue,
      );
      await ref.read(campaignsProvider.notifier).create(entity);
      if (!mounted) return;
      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _formErrors.setError(
        ref.read(prefabBackendProvider).parseError(e),
        const {'name', 'tags', 'keywords', 'channels', 'fallbacks'},
      );
    } finally {
      subscription.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefabTheme = PrefabTheme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Campaign'),
      ),
      body: Form(
        key: _formKey,
        onChanged: _formErrors.clearEdited,
        child: ListView(
          padding: prefabTheme.formPadding,
          children: [
            PrefabFormErrorBanner(errors: _formErrors),
            PrefabFieldError(
              errors: _formErrors,
              field: 'name',
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Required';
                    return null;
                  },
                ),
              ],
            ),
            PrefabFieldError(
              errors: _formErrors,
              field: 'tags',
              children: [
                PrefabTagsField(
                  label: 'Tags',
                  initialValue: _tagsValue,
                  onChanged: (v) => _tagsValue = v,
                ),
              ],
            ),
            PrefabFieldError(
              errors: _formErrors,
              field: 'keywords',
              children: [
                PrefabTagsField(
                  label: 'Keywords',
                  initialValue: _keywordsValue,
                  onChanged: (v) => _keywordsValue = v,
                  validator: (value) =>
                      value == null || value.isEmpty ? 'Required' : null,
                ),
              ],
            ),
            PrefabFieldError(
              errors: _formErrors,
              field: 'channels',
              children: [
                PrefabMultiSelectField<Channel>(
                  label: 'Channels',
                  options: Channel.values,
                  labelOf: (v) => v.name,
                  initialValue: _channelsValue,
                  onChanged: (v) => _channelsValue = v,
                ),
              ],
            ),
            PrefabFieldError(
              errors: _formErrors,
              field: 'fallbacks',
              children: [
                PrefabMultiSelectField<Channel>(
                  label: 'Fallbacks',
                  options: Channel.values,
                  labelOf: (v) => v.name,
                  initialValue: _fallbacksValue,
                  onChanged: (v) => _fallbacksValue = v,
                ),
              ],
            ),
            prefabTheme.saveButtonBuilder(
              context,
              'Create',
              _saving ? null : _save,
              _saving,
            ),
          ],
        ),
      ),
    );
  }
}

class CampaignEditScreen extends ConsumerStatefulWidget {
  final int id;

  const CampaignEditScreen({super.key, required this.id});

  @override
  ConsumerState<CampaignEditScreen> createState() => _CampaignEditScreenState();
}

class _CampaignEditScreenState extends ConsumerState<CampaignEditScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;
  final _formErrors = PrefabFormErrors();
  bool _prefilled = false;
  // ignore: unused_field
  Campaign? _item;
  final _nameController = TextEditingController();
  List<String> _tagsValue = [];
  List<String> _keywordsValue = [];
  List<Channel> _channelsValue = [];
  List<Channel> _fallbacksValue = [];

  @override
  void dispose() {
    _formErrors.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _prefillControllers(Campaign item) {
    _item = item;
    _nameController.text = item.name;
    _tagsValue = List.of(item.tags ?? const []);
    _keywordsValue = List.of(item.keywords);
    _channelsValue = List.of(item.channels ?? const []);
    _fallbacksValue = List.of(item.fallbacks);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    _formErrors.clear();
    setState(() => _saving = true);
    // Keep the (auto-dispose) provider alive while the request runs.
    final subscription = ref.listenManual(campaignsProvider, (_, __) {});
    try {
      final entity = Campaign(
        id: widget.id,
        name: _nameController.text,
        tags: _tagsValue.isEmpty ? null : _tagsValue,
        keywords: _keywordsValue,
        channels: _channelsValue.isEmpty ? null : _channelsValue,
        fallbacks: _fallbacksValue,
        weights: _item!.weights,
      );
      await ref.read(campaignsProvider.notifier).updateEntity(entity);
      if (!mounted) return;
      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _formErrors.setError(
        ref.read(prefabBackendProvider).parseError(e),
        const {'name', 'tags', 'keywords', 'channels', 'fallbacks'},
      );
    } finally {
      subscription.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncItem = ref.watch(campaignDetailProvider(widget.id));
    asyncItem.whenData((item) {
      if (!_prefilled) {
        _prefilled = true;
        _prefillControllers(item);
      }
    });
    final prefabTheme = PrefabTheme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Campaign'),
      ),
      body: asyncItem.when(
        loading: () => prefabTheme.loadingBuilder(context),
        error: (e, st) =>
            ref.read(prefabBackendProvider).parseError(e).isNotFound
                ? prefabTheme.notFoundBuilder(
                    context, () => context.go('/campaigns'))
                : prefabTheme.errorBuilder(context, e, st),
        data: (_) => Form(
          key: _formKey,
          onChanged: _formErrors.clearEdited,
          child: ListView(
            padding: prefabTheme.formPadding,
            children: [
              PrefabFormErrorBanner(errors: _formErrors),
              PrefabFieldError(
                errors: _formErrors,
                field: 'name',
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Name'),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Required';
                      return null;
                    },
                  ),
                ],
              ),
              PrefabFieldError(
                errors: _formErrors,
                field: 'tags',
                children: [
                  PrefabTagsField(
                    label: 'Tags',
                    initialValue: _tagsValue,
                    onChanged: (v) => _tagsValue = v,
                  ),
                ],
              ),
              PrefabFieldError(
                errors: _formErrors,
                field: 'keywords',
                children: [
                  PrefabTagsField(
                    label: 'Keywords',
                    initialValue: _keywordsValue,
                    onChanged: (v) => _keywordsValue = v,
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Required' : null,
                  ),
                ],
              ),
              PrefabFieldError(
                errors: _formErrors,
                field: 'channels',
                children: [
                  PrefabMultiSelectField<Channel>(
                    label: 'Channels',
                    options: Channel.values,
                    labelOf: (v) => v.name,
                    initialValue: _channelsValue,
                    onChanged: (v) => _channelsValue = v,
                  ),
                ],
              ),
              PrefabFieldError(
                errors: _formErrors,
                field: 'fallbacks',
                children: [
                  PrefabMultiSelectField<Channel>(
                    label: 'Fallbacks',
                    options: Channel.values,
                    labelOf: (v) => v.name,
                    initialValue: _fallbacksValue,
                    onChanged: (v) => _fallbacksValue = v,
                  ),
                ],
              ),
              prefabTheme.saveButtonBuilder(
                context,
                'Save',
                _saving ? null : _save,
                _saving,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

List<RouteBase> get $listFieldsRoutes => [
      GoRoute(
        path: '/campaigns',
        builder: (context, state) => const CampaignListScreen(),
        routes: [
          GoRoute(
            path: 'create',
            builder: (context, state) => const CampaignCreateScreen(),
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) => int.tryParse(
                        state.pathParameters['id']!) ==
                    null
                ? PrefabNotFoundScreen(
                    onBack: () => context.go(
                        PrefabNotFoundScreen.parentOf(state.matchedLocation)))
                : CampaignDetailScreen(
                    id: int.parse(state.pathParameters['id']!)),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (context, state) =>
                    int.tryParse(state.pathParameters['id']!) == null
                        ? PrefabNotFoundScreen(
                            onBack: () => context.go(
                                PrefabNotFoundScreen.parentOf(
                                    state.matchedLocation)))
                        : CampaignEditScreen(
                            id: int.parse(state.pathParameters['id']!)),
              ),
            ],
          ),
        ],
      ),
    ];

List<PrefabDestination> get $listFieldsDestinations => [
      const PrefabDestination(
        label: 'Campaign',
        icon: Icons.folder_outlined,
        path: '/campaigns',
      ),
    ];
