import 'package:flutter/material.dart';

/// Animate insertions, removals and button-driven moves without replacing the list.
class FamilyPlanSelectionList extends StatefulWidget {
  const FamilyPlanSelectionList({
    super.key,
    required this.ids,
    required this.itemBuilder,
  });
  final List<int> ids;
  final Widget Function(int id, int index) itemBuilder;
  @override
  State<FamilyPlanSelectionList> createState() =>
      _FamilyPlanSelectionListState();
}

class _FamilyPlanSelectionListState extends State<FamilyPlanSelectionList> {
  final _listKey = GlobalKey<AnimatedListState>();
  late final List<int> _ids = widget.ids.toList();

  @override
  void didUpdateWidget(FamilyPlanSelectionList oldWidget) {
    super.didUpdateWidget(oldWidget);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);
    void remove(int index) {
      final id = _ids.removeAt(index);
      final child = oldWidget.itemBuilder(id, oldWidget.ids.indexOf(id));
      _listKey.currentState!.removeItem(
        index,
        (_, animation) => IgnorePointer(child: _transition(child, animation)),
        duration: duration,
      );
    }

    for (var index = _ids.length - 1; index >= 0; index--) {
      if (!widget.ids.contains(_ids[index])) remove(index);
    }
    for (var target = 0; target < widget.ids.length; target++) {
      final id = widget.ids[target];
      if (target < _ids.length && _ids[target] == id) continue;
      final previous = _ids.indexOf(id);
      if (previous >= 0) remove(previous);
      _ids.insert(target, id);
      _listKey.currentState!.insertItem(target, duration: duration);
    }
  }

  Widget _transition(Widget child, Animation<double> animation) =>
      SizeTransition(
        sizeFactor: animation.drive(CurveTween(curve: Curves.easeInOutCubic)),
        alignment: Alignment.topCenter,
        child: FadeTransition(opacity: animation, child: child),
      );

  @override
  Widget build(BuildContext context) => AnimatedList(
    key: _listKey,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    padding: EdgeInsets.zero,
    initialItemCount: _ids.length,
    itemBuilder: (_, index, animation) =>
        _transition(widget.itemBuilder(_ids[index], index), animation),
  );
}
