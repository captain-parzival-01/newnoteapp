import 'package:flutter/material.dart';
import 'package:newnoteapp/database.dart';
import 'package:hive_flutter/hive_flutter.dart';

class SearchWidget extends StatefulWidget {
  final Function(List<TodoModel>) onSearch;

  SearchWidget({Key? key, required this.onSearch}) : super(key: key);

  @override
  _SearchWidgetState createState() => _SearchWidgetState();
}

class _SearchWidgetState extends State<SearchWidget> {
  List<TodoModel> filteredList = List.empty(growable: true);
  List<TodoModel> originalList = List.empty(growable: true);
  late Box<TodoList> box;

  TextEditingController searchController = TextEditingController();
  Color borderColor = Colors.blueAccent;
  double borderWidth = 2;

  @override
  void initState() {
    super.initState();
    try {
      box = Hive.box<TodoList>('todo_list_box');
      TodoList? todoListData = box.get('todos');
      if (todoListData != null) {
        // originalList = List.from(todoListData.items);
        originalList = List.from(todoListData.items);
        print('from searchwidget ${originalList[1].todo}');
      }
    } catch (e) {
      debugPrint('Error accessing Hive box: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    try {
      return ValueListenableBuilder(
        valueListenable: Hive.box<TodoList>('todo_list_box').listenable(),
        builder: (context, Box<TodoList> box, _) {
          try {
            // Refresh the original list automatically whenever the box changes
            final todoListData = box.get('todos');
            originalList = todoListData?.items ?? [];

            // If the search is empty, notify parent of the updated full list
            if (searchController.text.isEmpty) {
              Future.microtask(() => widget.onSearch(originalList));
            }

            final colorScheme = Theme.of(context).colorScheme;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: searchController,
                onChanged: (value) {
                  filterList(value);
                },
                style: TextStyle(color: colorScheme.onSurface),
                decoration: InputDecoration(
                  hintText: "Search tasks...",
                  hintStyle: TextStyle(color: colorScheme.onSurface.withOpacity(0.4)),
                  prefixIcon: Icon(Icons.search, color: colorScheme.primary),
                  filled: true,
                  fillColor: colorScheme.surface,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: colorScheme.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            );
          } catch (e) {
            debugPrint('Error inside ValueListenableBuilder: $e');
            return const Center(child: Text('Error loading search data'));
          }
        },
      );
    } catch (e) {
      debugPrint('Error accessing Hive box for listenable: $e');
      return const Center(child: Text('Search unavailable'));
    }
  }

  void filterList(String value) {
    if (value.isEmpty) {
      widget.onSearch(originalList);
      return;
    }
    filteredList = originalList.where((element) {
      return element.todo.toString().toLowerCase().contains(
        value.toLowerCase(),
      );
    }).toList();

    widget.onSearch(filteredList);
    setState(() {});
  }
}
