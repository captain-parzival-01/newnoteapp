import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:newnoteapp/database.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:newnoteapp/pages/view_todo_page.dart';

class BuildlistviewWidget extends StatefulWidget {
  final List<TodoModel> list;
  BuildlistviewWidget({Key? key, required this.list}) : super(key: key);

  @override
  _BuildlistviewWidgetState createState() => _BuildlistviewWidgetState();
}

class _BuildlistviewWidgetState extends State<BuildlistviewWidget> {
  late Box<TodoList> box;

  @override
  void initState() {
    super.initState();
    try {
      // Get the already-opened box from Hive
      box = Hive.box<TodoList>('todo_list_box');
    } catch (e) {
      print('Error accessing Hive box: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return widget.list.isEmpty
        ? SizedBox(
            width: double.infinity,
            child: Center(
              child: Text(
                'No todo',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onBackground.withOpacity(0.3),
                ),
              ),
            ),
          )
        : ListView.builder(
            itemCount: widget.list.length,
            itemBuilder: (context, index) {
              final reversedIndex = widget.list.length - 1 - index;
              final todo = widget.list[reversedIndex];
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  decoration: BoxDecoration(
                    color: todo.isDone
                        ? colorScheme.surfaceVariant.withOpacity(0.3)
                        : colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: colorScheme.outlineVariant.withOpacity(0.5),
                    ),
                  ),
                  clipBehavior: Clip.hardEdge,
                  child: Slidable(
                    key: ValueKey(todo.todo),
                    endActionPane: ActionPane(
                      motion: const ScrollMotion(),
                      extentRatio: .30,
                      children: [
                        SlidableAction(
                          onPressed: (context) {
                            deleteListItem(reversedIndex);
                          },
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                          icon: Icons.delete,
                          label: 'Delete',
                        ),
                      ],
                    ),
                    child: ListTile(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) {
                              return ViewTodoPage(todo: todo);
                            },
                          ),
                        );
                      },
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      tileColor: Colors.transparent,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      title: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 300),
                        style: TextStyle(
                          color: todo.isDone
                              ? colorScheme.onSurface.withOpacity(0.5)
                              : colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          decoration: todo.isDone
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                        child: Text(todo.todo.toString()),
                      ),
                      subtitle: todo.description != null &&
                              todo.description!.isNotEmpty
                          ? Text(
                              todo.description.toString(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: colorScheme.onSurface.withOpacity(0.6),
                              ),
                            )
                          : null,
                      leading: IconButton(
                        icon: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          transitionBuilder: (child, animation) =>
                              ScaleTransition(scale: animation, child: child),
                          child: Icon(
                            todo.isDone
                                ? Icons.check_circle
                                : Icons.circle_outlined,
                            key: ValueKey(todo.isDone),
                            color: todo.isDone ? Colors.green : colorScheme.primary,
                          ),
                        ),
                        onPressed: () {
                          setState(() {
                            widget.list[reversedIndex].isDone =
                                !widget.list[reversedIndex].isDone;
                            box.put('todos', TodoList(items: widget.list));
                          });
                        },
                      ),
                    ),
                  ),
                ),
              );
            },
          );
  }

  void deleteListItem(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Delete Todo?'),
          content: Text('You are about to delete this todo. Are your sure?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (widget.list.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Nothing to delete"),
                      duration: Duration(seconds: 2),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  Navigator.pop(context);
                  return;
                }
                setState(() {
                  widget.list.removeAt(index);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Todo deleted"),
                      duration: Duration(seconds: 2),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  box.put('todos', TodoList(items: widget.list));
                  Navigator.pop(context);
                });
              },
              child: Text("Delete"),
            ),
          ],
        );
      },
    );
  }
}
