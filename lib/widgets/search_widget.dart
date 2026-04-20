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

            return SizedBox(
              width: double.infinity,
              child: TextField(
                controller: searchController,
                onChanged: (value) {
                  filterList(value);
                },
                decoration: InputDecoration(
                  hintText: "Search...",
                  suffixIcon: const Icon(Icons.search),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: borderColor,
                      width: borderWidth,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: borderColor,
                      width: borderWidth,
                    ),
                  ),
                  labelText: 'Search...',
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
