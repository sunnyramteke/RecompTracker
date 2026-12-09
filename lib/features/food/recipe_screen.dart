import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart' hide Stepper;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../app/providers.dart';
import '../../content/content.dart';
import '../../engine/kitchen_units.dart';
import '../../engine/recipe_scale.dart';
import '../../ui/ui.dart';

/// Whether the device has a network connection (09 External links). Overridden in tests.
final onlineProvider = StreamProvider.autoDispose<bool>((ref) async* {
  bool any(List<ConnectivityResult> r) =>
      r.any((c) => c != ConnectivityResult.none);
  final c = Connectivity();
  yield any(await c.checkConnectivity());
  yield* c.onConnectivityChanged.map(any);
});

Uri videoSearchUri(String search) => Uri.parse(
  'https://www.youtube.com/results?search_query=${Uri.encodeQueryComponent(search)}',
);

/// Recipe cooking view (02 B, US-38). Route /food/recipe/:id, full screen.
class RecipeScreen extends ConsumerWidget {
  const RecipeScreen(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(contentProvider)
      .when(
        data: (c) {
          final r = c.recipes.recipes[id];
          if (r == null) {
            return Scaffold(
              appBar: AppBar(),
              body: const EmptyState(
                icon: Icons.menu_book,
                message: 'Recipe not found',
              ),
            );
          }
          return _Recipe(r, c.recipes);
        },
        loading: () => const Scaffold(
          body: Center(
            child: CircularProgressIndicator(semanticsLabel: 'Loading'),
          ),
        ),
        error: (e, _) => Scaffold(
          appBar: AppBar(),
          body: EmptyState(
            icon: Icons.error_outline,
            message: 'Recipes could not be loaded\n\n$e',
          ),
        ),
      );
}

class _Recipe extends ConsumerStatefulWidget {
  const _Recipe(this.recipe, this.recipes);
  final Recipe recipe;
  final Recipes recipes;

  @override
  ConsumerState<_Recipe> createState() => _RecipeState();
}

class _RecipeState extends ConsumerState<_Recipe> {
  var _servings = 1;
  final _ticked = <int>{},
      _done = <int>{}; // in memory only: reset when the recipe closes

  void _step(int d) => setState(
    () => _servings = (_servings + d).clamp(minServings, maxServings),
  );

  // A failed wake lock only costs the screen-on convenience.
  void _keepAwake(bool on) =>
      WakelockPlus.toggle(enable: on)
          .catchError((Object e) => debugPrint('Wake lock: $e'));

  @override
  void initState() {
    super.initState();
    _keepAwake(true);
  }

  @override
  void dispose() {
    _keepAwake(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.recipe;
    final ingredients = scaleIngredients(
      widget.recipes.foods[r.foodId]?.ingredients ?? const [],
      _servings,
    );
    final text = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    final online = ref.watch(onlineProvider).value ?? true;

    Widget note(String label, String body) => AppCard(
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            TextSpan(text: body),
          ],
        ),
        style: text.bodyLarge?.copyWith(color: c.ink),
      ),
    );
    Widget stepBtn(IconData icon, String label, int d) => Semantics(
      label: label,
      button: true,
      excludeSemantics: true,
      onTap: () => _step(d),
      child: IconButton.filledTonal(
        constraints: const BoxConstraints.tightFor(width: 48, height: 48),
        onPressed: () => _step(d),
        icon: Icon(icon),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(r.name, maxLines: 2, overflow: TextOverflow.ellipsis),
        actions: [
          if (r.timeMin != null)
            Padding(
              padding: const EdgeInsets.only(right: AppSpace.l),
              child: Row(
                children: [
                  const Icon(Icons.timer_outlined, size: 20),
                  const SizedBox(width: AppSpace.xs),
                  Text('${r.timeMin} min', style: tabular(text.bodyMedium)),
                ],
              ),
            ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpace.screen,
          AppSpace.screen,
          AppSpace.screen,
          AppSpace.screen + pillClearance(context),
        ),
        children: [
          AppCard(
            child: Row(
              children: [
                Text('For', style: text.titleMedium),
                const SizedBox(width: AppSpace.s),
                stepBtn(Icons.remove, 'Decrease servings', -1),
                Expanded(
                  child: Text(
                    '$_servings ${_servings > 1 ? 'servings' : 'serving'}',
                    textAlign: TextAlign.center,
                    style: tabular(text.titleLarge),
                  ),
                ),
                stepBtn(Icons.add, 'Increase servings', 1),
              ],
            ),
          ),
          const SectionLabel('Ingredients · tap to tick'),
          for (final (n, i) in ingredients.indexed)
            _ingredient(
              i,
              ticked: _ticked.contains(n),
              onChanged: (on) =>
                  setState(() => on ? _ticked.add(n) : _ticked.remove(n)),
            ),
          const SectionLabel('Steps · tap when done'),
          for (final (n, s) in r.steps.indexed)
            _StepRow(
              n + 1,
              s,
              done: _done.contains(n),
              onTap: () => setState(
                () => _done.contains(n) ? _done.remove(n) : _done.add(n),
              ),
            ),
          if (r.batchCook != null) ...[
            const SizedBox(height: AppSpace.m),
            note('Batch cook', r.batchCook!),
          ],
          if (r.quickVersion != null) ...[
            const SizedBox(height: AppSpace.m),
            note('Quick', r.quickVersion!),
          ],
          if (r.note != null) ...[
            const SizedBox(height: AppSpace.m),
            note('Note', r.note!),
          ],
          if (r.youtubeSearch != null) ...[
            const SizedBox(height: AppSpace.l),
            AppButton(
              icon: online ? Icons.play_arrow : Icons.wifi_off,
              label: 'Find a video',
              onPressed: online
                  ? () => launchUrl(
                      videoSearchUri(r.youtubeSearch!),
                      mode: LaunchMode.externalApplication,
                    )
                  : null,
            ),
            if (!online)
              Padding(
                padding: const EdgeInsets.only(top: AppSpace.xs),
                child: Text(
                  'Needs internet',
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(color: c.muted),
                ),
              ),
          ],
        ],
      ),
    );
  }

  // shortcut: CheckRow's quantity is unbounded (lib/ui is not US-71's); long ones ("to taste (about ¼ tsp)") go
  // into the label. Drop once CheckRow wraps the quantity in Flexible.
  Widget _ingredient(
    FoodIngredient i, {
    required bool ticked,
    required ValueChanged<bool> onChanged,
  }) {
    final info = widget.recipes.ingredients[i.id];
    final name = _name(info, i);
    final qty = kitchenQty(i.id, info?.unit ?? 'g', i.qty);
    final long = qty.length > 12;
    return CheckRow(
      label: long ? '$name · $qty' : name,
      quantity: long ? null : qty,
      checked: ticked,
      onChanged: onChanged,
    );
  }
}

String _name(Ingredient? info, FoodIngredient item) => info == null
    ? item.id
    : info.localName == null
    ? info.name
    : '${info.name} (${info.localName})';

class _StepRow extends StatelessWidget {
  const _StepRow(this.n, this.text, {required this.done, required this.onTap});
  final int n;
  final String text;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final fade = done ? c.ink.withValues(alpha: 0.62) : c.ink;
    return Semantics(
      checked: done,
      excludeSemantics: true,
      label: 'Step $n, $text',
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.s),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? c.success : c.surface2,
                ),
                child: done
                    ? Icon(Icons.check_rounded, size: 18, color: c.onSuccess)
                    : Text(
                        '$n',
                        style: tabular(
                          Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: c.ink),
                        ),
                      ),
              ),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: Text(
                  text,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: fade,
                    height: 1.5,
                    decoration: done ? TextDecoration.lineThrough : null,
                    decorationColor: fade,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
