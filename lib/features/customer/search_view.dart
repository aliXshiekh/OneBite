import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/state/catalog_controller.dart';
import '../../core/widgets/common.dart';
import 'item_widgets.dart';

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  static const _key = 'recent_searches';
  final _controller = TextEditingController();
  String _query = '';
  List<String> _recent = [];

  @override
  void initState() {
    super.initState();
    _loadRecent();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadRecent() async {
    try {
      final p = await SharedPreferences.getInstance();
      if (mounted) setState(() => _recent = p.getStringList(_key) ?? []);
    } catch (_) {}
  }

  Future<void> _remember(String q) async {
    final s = q.trim();
    if (s.length < 2) return;
    final next = [s, ..._recent.where((e) => e.toLowerCase() != s.toLowerCase())].take(8).toList();
    setState(() => _recent = next);
    try {
      (await SharedPreferences.getInstance()).setStringList(_key, next);
    } catch (_) {}
  }

  Future<void> _clearRecent() async {
    setState(() => _recent = []);
    try {
      (await SharedPreferences.getInstance()).remove(_key);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogController>();
    final results = catalog.search(_query);
    final t = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: (v) => setState(() => _query = v),
            onSubmitted: _remember,
            decoration: InputDecoration(
              hintText: 'Search for food…',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _controller.clear();
                        setState(() => _query = '');
                      }),
            ),
          ),
        ),
      ),
      body: MaxWidth(
        width: 760,
        child: _query.trim().isEmpty
            ? ListView(padding: const EdgeInsets.all(20), children: [
                if (_recent.isNotEmpty) ...[
                  SectionTitle('Recent searches',
                      trailing: TextButton(onPressed: _clearRecent, child: const Text('Clear'))),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final s in _recent)
                      ActionChip(
                        avatar: const Icon(Icons.history_rounded, size: 18),
                        label: Text(s),
                        onPressed: () {
                          _controller.text = s;
                          setState(() => _query = s);
                        },
                      ),
                  ]),
                ] else
                  const Padding(
                    padding: EdgeInsets.only(top: 80),
                    child: EmptyView(
                        icon: Icons.search_rounded,
                        title: 'What are you craving?',
                        message: 'Search by dish name or ingredient.'),
                  ),
              ])
            : results.isEmpty
                ? EmptyView(
                    icon: Icons.search_off_rounded,
                    title: 'No results',
                    message: 'Nothing matches "$_query".')
                : ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => GestureDetector(
                        onTap: () => _remember(_query), behavior: HitTestBehavior.translucent, child: ItemRow(results[i])),
                  ),
      ),
      backgroundColor: t.scaffoldBackgroundColor,
    );
  }
}
