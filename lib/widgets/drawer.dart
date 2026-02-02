import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_home/core/constants/routes.dart';

class MyDrawer extends StatefulWidget {
  const MyDrawer({super.key});

  @override
  State<MyDrawer> createState() => _MyDrawerState();
}

class _MyDrawerState extends State<MyDrawer> {
  @override
  Widget build(BuildContext context) {
    final currentRoute = GoRouterState.of(context).uri.toString();

    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(child: Text("SmartHome")),
          ListTile(
            title: Text("Home"),
            selected: currentRoute == AppRoutes.home,
            selectedTileColor: Theme.of(context).colorScheme.primaryContainer,
            selectedColor: Theme.of(context).colorScheme.onPrimaryContainer,
            onTap: () => context.go(AppRoutes.home),
          ),
          ListTile(
            title: Text("Switch Controller Setup"),
            selected: currentRoute == AppRoutes.switchControllerSetup,
            selectedTileColor: Theme.of(context).colorScheme.primaryContainer,
            selectedColor: Theme.of(context).colorScheme.onPrimaryContainer,
            onTap: () => context.push(AppRoutes.switchControllerSetup),
          ),
        ],
      ),
    );
  }
}
