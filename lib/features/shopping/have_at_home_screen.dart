import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/shopping_queries.dart';
import '../../ui/ui.dart';
import 'shopping_providers.dart';

final _haveProvider = StreamProvider.autoDispose(
  (ref) => ref.watch(databaseProvider).watchHave(ref.watch(todayProvider)),
);

/// Have at home (03 C, US-41). Route /food/shopping/have.
class HaveAtHomeScreen extends ConsumerStatefulWidget {
  const HaveAtHomeScreen({super.key});

  @override
  ConsumerState<HaveAtHomeScreen> createState() => _HaveAtHomeScreenState();
}

class _HaveAtHomeScreenState extends ConsumerState<HaveAtHomeScreen> {
  String _q = '';
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ingredients = ref.watch(ingredientsProvider).value;
    final have = ref.watch(_haveProvider).value;
    // shortcut: marks last until the end of the default period's list, not the one on screen.
    final period = ref
        .watch(shoppingPeriodProvider(ref.watch(defaultPeriodProvider)))
        .value;
    if (ingredients == null || have == null || period == null) {
      return Scaffold(
        appBar: const GlassAppBar(title: 'Have at home'),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final marks = {for (final h in have) h.ingredientId: h};
    final q = _q.toLowerCase();
    final shown =
        ingredients.values
            .where(
              (i) =>
                  i.name.toLowerCase().contains(q) ||
                  (i.localName?.toLowerCase().contains(q) ?? false),
            )
            .toList()
          ..sort((a, b) => a.name.compareTo(b.name));
    final db = ref.read(databaseProvider);
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const GlassAppBar(title: 'Have at home'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpace.m),
            child: SearchField(
              controller: _search,
              hint: 'Search ingredients',
              onChanged: (v) => setState(() => _q = v),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                AppSpace.m,
                0,
                AppSpace.m,
                AppSpace.xl + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                ListCard(
                  children: [
                    for (final i in shown)
                      Padding(
                        key: ValueKey(i.id),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.l,
                          vertical: AppSpace.s,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(i.name, style: t.bodyLarge),
                                  TextFormField(
                                    initialValue:
                                        marks[i.id]?.qty?.toString() ?? '',
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    decoration: InputDecoration(
                                      isDense: true,
                                      labelText:
                                          'Amount at home (${i.unit}), optional',
                                    ),
                                    onChanged: (v) => db.putHave(
                                      i.id,
                                      haveEnough:
                                          marks[i.id]?.haveEnough ?? false,
                                      qty: double.tryParse(v),
                                      until: period.end,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Semantics(
                              label: 'Have enough',
                              child: Switch(
                                value: marks[i.id]?.haveEnough ?? false,
                                onChanged: (on) => db.putHave(
                                  i.id,
                                  haveEnough: on,
                                  qty: marks[i.id]?.qty,
                                  until: period.end,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
