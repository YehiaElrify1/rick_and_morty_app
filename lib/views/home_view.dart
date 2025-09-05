import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../viewmodels/character_viewmodel.dart';
import 'detail_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final ScrollController _sc = ScrollController();
  final TextEditingController _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _sc.addListener(() {
      final vm = context.read<CharacterViewModel>();
      if (_sc.position.pixels >= _sc.position.maxScrollExtent - 300 &&
          !vm.loading && vm.hasMore) {
        vm.fetch();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rick & Morty'),
        actions: [
          IconButton(onPressed: () => _openFilters(),
              icon: const Icon(Icons.tune_rounded)),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: _buildSearch(context),
          ),
        ),
      ),
      body: Consumer<CharacterViewModel>(builder: (c, vm, _) {
        if (vm.loading && vm.items.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (vm.error != null && vm.items.isEmpty) {
          return Center(child: Text('Error: ${vm.error}'));
        }
        if (vm.items.isEmpty) {
          return const Center(child: Text('No characters found'));
        }
        return RefreshIndicator(
          onRefresh: () => vm.refresh(),
          child: GridView.builder(
            controller: _sc,
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.72,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12
            ),
            itemCount: vm.items.length + (vm.hasMore ? 1 : 0),
            itemBuilder: (context, i) {
              if (i >= vm.items.length) {
                // loader cell
                return const Center(child: CircularProgressIndicator());
              }
              final c = vm.items[i];
              return GestureDetector(
                onTap: () =>
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) =>
                        DetailView(character: c))),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: CachedNetworkImage(imageUrl: c.image,
                            fit: BoxFit.cover,
                            placeholder: (_, __) =>
                            const Center(child: CircularProgressIndicator())),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Container(width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                      color: c.status.toLowerCase() == 'alive'
                                          ? Colors.green
                                          : c.status.toLowerCase() == 'dead'
                                          ? Theme
                                          .of(context)
                                          .colorScheme
                                          .error
                                          : Theme
                                          .of(context)
                                          .colorScheme
                                          .outline, shape: BoxShape.circle)),
                              const SizedBox(width: 8),
                              Expanded(child: Text(c.name, maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700))),
                              IconButton(
                                onPressed: () =>
                                    context
                                        .read<CharacterViewModel>()
                                        .toggleFavorite(c.id),
                                icon: Icon(context
                                    .watch<CharacterViewModel>()
                                    .isFavorite(c.id) ? Icons.favorite : Icons
                                    .favorite_border),
                              )
                            ]),
                            const SizedBox(height: 6),
                            Text('${c.species} • ${c.gender}',
                                style: TextStyle(color: Theme
                                    .of(context)
                                    .colorScheme
                                    .onSurfaceVariant, fontSize: 12)),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }

  Widget _buildSearch(BuildContext context) {
    final vm = context.read<CharacterViewModel>();
    _search.text = vm.query;
    return Container(
      decoration: BoxDecoration(color: Theme
          .of(context)
          .colorScheme
          .surfaceVariant, borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        const SizedBox(width: 10),
        const Icon(Icons.search_rounded),
        const SizedBox(width: 8),
        Expanded(child: TextField(controller: _search,
            decoration: const InputDecoration(
                border: InputBorder.none, hintText: 'Search characters...'),
            textInputAction: TextInputAction.search,
            onSubmitted: (v) {
              vm.applyFilters(q: v);
            })),
        if (_search.text.isNotEmpty) IconButton(onPressed: () {
          _search.clear();
          vm.applyFilters(q: '');
        }, icon: const Icon(Icons.clear_rounded))
      ]),
    );
  }

  void _openFilters() {
    final vm = context.read<CharacterViewModel>();
    showModalBottomSheet(context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
        builder: (ctx) {
          final sCtrl = TextEditingController(text: vm.species);
          String status = vm.status;
          String gender = vm.gender;
          return StatefulBuilder(builder: (ctx, setState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery
                  .of(ctx)
                  .viewInsets
                  .bottom),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Column(mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(child: Container(
                            width: 40, height: 4, decoration: BoxDecoration(
                            color: Theme
                                .of(context)
                                .colorScheme
                                .outlineVariant,
                            borderRadius: BorderRadius.circular(100)))),
                        const SizedBox(height: 8),
                        const Text('Filters', style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 12),
                        Row(children: [
                          Expanded(child: DropdownButtonFormField<String>(
                              value: status,
                              items: ['Any', 'Alive', 'Dead', 'unknown']
                                  .map((e) =>
                                  DropdownMenuItem(value: e, child: Text(e)))
                                  .toList(),
                              onChanged: (v) => setState(() => status = v!))),
                          const SizedBox(width: 12),
                          Expanded(child: DropdownButtonFormField<String>(
                              value: gender,
                              items: [
                                'Any',
                                'Female',
                                'Male',
                                'Genderless',
                                'unknown'
                              ]
                                  .map((e) =>
                                  DropdownMenuItem(value: e, child: Text(e)))
                                  .toList(),
                              onChanged: (v) => setState(() => gender = v!))),
                        ]),
                        const SizedBox(height: 12),
                        TextField(controller: sCtrl,
                            decoration: const InputDecoration(
                                labelText: 'Species (optional)')),
                        const SizedBox(height: 16),
                        Row(children: [
                          Expanded(child: OutlinedButton.icon(onPressed: () {
                            setState(() {
                              status = 'Any';
                              gender = 'Any';
                              sCtrl.clear();
                            });
                          },
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('Reset'))),
                          const SizedBox(width: 12),
                          Expanded(child: FilledButton.icon(onPressed: () {
                            Navigator.of(context).pop();
                            vm.applyFilters(
                                s: status, g: gender, sp: sCtrl.text);
                          },
                              icon: const Icon(Icons.check_rounded),
                              label: const Text('Apply'))),
                        ])
                      ]),
                ),
              ),
            );
          });
        });
  }
}
