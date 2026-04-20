import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:newnoteapp/database.dart';
import 'package:hive_flutter/hive_flutter.dart';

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
    return widget.list.isEmpty
        ? SizedBox(
            width: double.infinity,
            child: Center(
              child: Text(
                'No todo',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
          )
        : ListView.builder(
            itemCount: widget.list.length,
            // separatorBuilder: (context, index) => Divider(
            //   height: 1,
            //   thickness: 1,
            //   color: Colors.grey.shade300,
            // ),
            itemBuilder: (context, index) {
              final todo = widget.list[index];
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8.0,
                  vertical: 8.0,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: todo.isDone ? Colors.green.shade50 : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  clipBehavior: Clip.hardEdge,
                  child: Slidable(
                    key: ValueKey(index),

                    endActionPane: ActionPane(
                      motion: ScrollMotion(),
                      extentRatio: .30,
                      children: [
                        SlidableAction(
                          onPressed: (context) {
                            deleteListItem(index);
                            // setState(() {
                            //   widget.list.removeAt(index);
                            //   box.put('todos', TodoList(items: widget.list));
                            // });
                          },
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          icon: Icons.delete,
                          label: 'Delete',
                        ),
                      ],
                    ),

                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      tileColor: Colors.transparent,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      title: Text(
                        todo.todo.toString(),
                        style: TextStyle(
                          color: todo.isDone ? Colors.green : Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      subtitle:
                          todo.description != null &&
                              todo.description!.isNotEmpty
                          ? Text(
                              todo.description.toString(),
                              style: const TextStyle(fontSize: 12),
                            )
                          : null,
                      trailing: IconButton(
                        icon: todo.isDone
                            ? const Icon(Icons.undo)
                            : const Icon(Icons.done, color: Colors.green),
                        onPressed: () {
                          setState(() {
                            widget.list[index].isDone =
                                !widget.list[index].isDone;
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
