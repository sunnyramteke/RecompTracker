import 'package:flutter/material.dart';

import 'glass_layer.dart';
import 'theme/app_colors.dart';

/// Space scrollable content needs below it so the last item clears the pill.
double pillClearance(BuildContext context) =>
    84 + MediaQuery.paddingOf(context).bottom;

/// Floating glass pill with five tabs (01 PillNavBar).
class PillNavBar extends StatelessWidget {
  const PillNavBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const _items = [
    (Icons.calendar_today_rounded, 'Today'),
    (Icons.fitness_center_rounded, 'Train'),
    (Icons.restaurant_rounded, 'Food'),
    (Icons.show_chart_rounded, 'Progress'),
    (Icons.more_horiz_rounded, 'More'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        14,
        0,
        14,
        12 + MediaQuery.paddingOf(context).bottom,
      ),
      child: GlassLayer(
        radius: BorderRadius.circular(24),
        edge: GlassEdge.all,
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == selectedIndex,
                    label: _items[i].$2,
                    excludeSemantics: true,
                    child: InkResponse(
                      onTap: () => onSelected(i),
                      child: Center(
                        child: i == selectedIndex
                            ? Container(
                                width: 52,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: c.brand,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: _tab(_items[i], c.onBrand, 10),
                              )
                            : _tab(_items[i], c.muted, 11),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tab((IconData, String) it, Color color, double size) =>
      Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(it.$1, size: 20, color: color),
          Text(
            it.$2,
            maxLines: 1,
            overflow: TextOverflow.visible,
            style: TextStyle(
              fontSize: size,
              color: color,
              height: 1.1,
              fontWeight: size == 10 ? FontWeight.w500 : FontWeight.w400,
            ),
          ),
        ],
      );
}
