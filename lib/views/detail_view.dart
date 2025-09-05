
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/character.dart';

class DetailView extends StatelessWidget {
  final Character character;

  const DetailView({super.key, required this.character});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 320,
          leading: IconButton(onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back_rounded)),
          flexibleSpace: FlexibleSpaceBar(
            title: Text(
                character.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            background: Stack(children: [
              CachedNetworkImage(imageUrl: character.image,
                  fit: BoxFit.cover,
                  width: double.infinity),
              DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.1),
                    Colors.black.withOpacity(0.5)
                  ])))
            ]),
          ),
        ),
        SliverPadding(padding: const EdgeInsets.all(16),
            sliver: SliverList(delegate: SliverChildListDelegate([
              Wrap(spacing: 8, runSpacing: 8, children: [
                _chip(context, character.status, Icons.favorite),
                _chip(context, character.species, Icons.pets),
                _chip(context, character.gender, Icons.wc),
                _chip(
                    context, 'Episodes: ${character.episode.length}', Icons.tv),
              ]),
              const SizedBox(height: 16),
              _infoRow(
                  context, Icons.public_rounded, 'Origin', character.origin),
              const SizedBox(height: 8),
              _infoRow(context, Icons.place_rounded, 'Last known',
                  character.location),
              const SizedBox(height: 16),
              Text('Episodes', style: Theme
                  .of(context)
                  .textTheme
                  .titleMedium),
              const SizedBox(height: 8),
              Wrap(spacing: 8, children: character.episode.take(12).map((e) {
                final id = e
                    .split('/')
                    .last;
                return Chip(label: Text('Ep $id'));
              }).toList()),
            ])))
      ]),
    );
  }

  Widget _chip(BuildContext c, String text, IconData icon) =>
      Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(color: Theme
              .of(c)
              .colorScheme
              .surfaceVariant, borderRadius: BorderRadius.circular(100)),
          child: Row(mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 14),
                const SizedBox(width: 6),
                Text(text)
              ]));

  Widget _infoRow(BuildContext c, IconData icon, String label, String value) =>
      Container(padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Theme
                  .of(c)
                  .colorScheme
                  .outlineVariant)),
          child: Row(children: [
            Icon(icon),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TextStyle(color: Theme
                      .of(c)
                      .colorScheme
                      .onSurfaceVariant, fontSize: 12)),
                  const SizedBox(height: 6),
                  Text(value,
                      style: const TextStyle(fontWeight: FontWeight.w700))
                ]))
          ]));
}