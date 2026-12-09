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
  final _ticked = <int>{}; // in memory only: resets when the recipe closes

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
    final food = AppColors.of(context).foodText;
    final online = ref.watch(onlineProvider).value ?? true;

    Widget header(String s) => Padding(
      padding: const EdgeInsets.only(top: AppSpace.l, bottom: AppSpace.xs),
      child: Text(s, style: text.titleSmall?.copyWith(color: food)),
    );
    Widget note(IconData icon, String label, String body) => AppCard(
      child: Text.rich(
        TextSpan(
          children: [
            WidgetSpan(child: Icon(icon, size: 18, color: food)),
            TextSpan(
              text: ' $label: ',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: body),
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(r.name),
        actions: [
          if (r.timeMin != null)
            Padding(
              padding: const EdgeInsets.only(right: AppSpace.l),
              child: Row(
                children: [
                  const Icon(Icons.timer_outlined, size: 20),
                  const SizedBox(width: AppSpace.xs),
                  Text('${r.timeMin} min'),
                ],
              ),
            ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(AppSpace.screen, AppSpace.screen,
            AppSpace.screen, AppSpace.screen + pillClearance(context)),
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpace.m,
            children: [
              Text('For', style: text.titleMedium),
              Stepper(
                label: 'servings',
                value: '$_servings',
                onMinus: () => setState(
                  () => _servings = (_servings - 1).clamp(
                    minServings,
                    maxServings,
                  ),
                ),
                onPlus: () => setState(
                  () => _servings = (_servings + 1).clamp(
                    minServings,
                    maxServings,
                  ),
                ),
              ),
              Text(
                _servings > 1 ? 'servings' : 'serving',
                style: text.titleMedium,
              ),
            ],
          ),
          header('INGREDIENTS'),
          for (final (n, i) in ingredients.indexed)
            _IngredientRow(
              widget.recipes.ingredients[i.id],
              i,
              ticked: _ticked.contains(n),
              onChanged: (on) =>
                  setState(() => on ? _ticked.add(n) : _ticked.remove(n)),
            ),
          header('STEPS'),
          StepList(steps: r.steps),
          if (r.batchCook != null) ...[
            const SizedBox(height: AppSpace.m),
            note(Icons.event, 'Batch cook', r.batchCook!),
          ],
          if (r.quickVersion != null) ...[
            const SizedBox(height: AppSpace.m),
            note(Icons.bolt, 'Quick', r.quickVersion!),
          ],
          if (r.note != null) ...[
            const SizedBox(height: AppSpace.m),
            note(Icons.info_outline, 'Note', r.note!),
          ],
          if (r.youtubeSearch != null) ...[
            const SizedBox(height: AppSpace.l),
            AppButton(
              icon: online ? Icons.play_arrow : Icons.wifi_off,
              label: online ? 'Find a video' : 'Needs internet',
              onPressed: online
                  ? () => launchUrl(
                      videoSearchUri(r.youtubeSearch!),
                      mode: LaunchMode.externalApplication,
                    )
                  : null,
            ),
          ],
        ],
      ),
    );
  }
}

class _IngredientRow extends StatelessWidget {
  const _IngredientRow(
    this.info,
    this.item, {
    required this.ticked,
    required this.onChanged,
  });
  final Ingredient? info;
  final FoodIngredient item;
  final bool ticked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final name = info == null
        ? item.id
        : info!.localName == null
        ? info!.name
        : '${info!.name} (${info!.localName})';
    final style = TextStyle(
      decoration: ticked ? TextDecoration.lineThrough : null,
    );
    return CheckboxListTile(
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      value: ticked,
      onChanged: (v) => onChanged(v!),
      title: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(name, style: style)),
          const SizedBox(width: AppSpace.s),
          Flexible(
            child: Text(
              kitchenQty(item.id, info?.unit ?? 'g', item.qty),
              textAlign: TextAlign.end,
              style: tabular(style),
            ),
          ),
        ],
      ),
    );
  }
}
