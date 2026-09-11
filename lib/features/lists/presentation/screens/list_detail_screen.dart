import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../domain/entities/shopping_list.dart';
import '../../domain/usecases/watch_list_use_case.dart';

/// Placeholder list detail screen: just enough to make
/// `ListDetailRoute(listId: ...)` navigable from [ListsScreen]. Task 4
/// replaces this with items, add-item, reorder and delete.
@RoutePage()
class ListDetailScreen extends StatelessWidget {
  const ListDetailScreen({super.key, required this.listId});

  final String listId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: StreamBuilder<ShoppingList?>(
          stream: getIt<WatchListUseCase>()(listId),
          builder: (BuildContext context, AsyncSnapshot<ShoppingList?> snap) {
            return Center(child: Text(snap.data?.name ?? ''));
          },
        ),
      ),
    );
  }
}
