import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Bottom navigation shell shared by the main sections.
class ScaffoldWithNav extends StatelessWidget {
  const ScaffoldWithNav({
    super.key,
    required this.navigationShell,
    this.showNavigation = true,
  });

  final StatefulNavigationShell navigationShell;
  final bool showNavigation;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: showNavigation
          ? DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
              ),
              child: NavigationBar(
                animationDuration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 150),
                selectedIndex: navigationShell.currentIndex,
                onDestinationSelected: (index) => navigationShell.goBranch(
                  index,
                  initialLocation: index == navigationShell.currentIndex,
                ),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.dashboard_outlined),
                    selectedIcon: Icon(Icons.dashboard),
                    label: 'Dashboard',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.work_outline),
                    selectedIcon: Icon(Icons.work),
                    label: 'Jobs',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.people_outline),
                    selectedIcon: Icon(Icons.people),
                    label: 'Candidates',
                  ),
                ],
              ),
            )
          : null,
    );
  }
}

class BranchNavigatorStack extends StatefulWidget {
  const BranchNavigatorStack({
    super.key,
    required this.index,
    required this.branches,
  });

  final int index;
  final List<Widget> branches;

  @override
  State<BranchNavigatorStack> createState() => _BranchNavigatorStackState();
}

class _BranchNavigatorStackState extends State<BranchNavigatorStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 150),
    value: 1,
  );
  late final Animation<Offset> _position = _controller
      .drive(CurveTween(curve: Curves.easeOutCubic))
      .drive(Tween(begin: const Offset(0, 0.018), end: Offset.zero));

  @override
  void didUpdateWidget(BranchNavigatorStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index != oldWidget.index) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = 1;
      } else {
        _controller.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRect(
    child: SlideTransition(
      position: _position,
      child: IndexedStack(
        sizing: StackFit.expand,
        index: widget.index,
        children: [
          for (final (index, branch) in widget.branches.indexed)
            Offstage(
              offstage: index != widget.index,
              child: TickerMode(enabled: index == widget.index, child: branch),
            ),
        ],
      ),
    ),
  );
}
