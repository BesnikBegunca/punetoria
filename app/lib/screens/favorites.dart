import 'package:flutter/material.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen(this.store, {super.key});
  final Store store;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (context, _) => Scaffold(
          body: Column(children: [
            YellowHeader(
              child: Row(children: [
                const BackSquare(),
                const SizedBox(width: 14),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text('Të preferuarat', style: type(23, w: 800, wide: 110, height: 1.1)),
                  ),
                ),
              ]),
            ),
            Expanded(
              child: store.favorites.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text('Ende nuk ke ruajtur asgjë. Prek zemrën te një vegël dhe e gjen këtu.',
                          style: type(16, color: inkSoft, height: 1.5)),
                    )
                  : CustomScrollView(slivers: [
                      const SliverToBoxAdapter(child: SizedBox(height: 12)),
                      ProductGrid(store, store.favorites),
                    ]),
            ),
          ]),
        ),
      );
}
