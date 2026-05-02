import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:newnoteapp/database.dart';
import 'package:newnoteapp/main.dart';
import 'package:newnoteapp/pages/add_todo_page.dart';
import 'package:newnoteapp/pages/settings_page.dart';
import 'package:newnoteapp/services/noti_services.dart';
import 'package:newnoteapp/widgets/buildListView_widget.dart';
import 'package:newnoteapp/widgets/search_widget.dart';
import 'package:newnoteapp/widgets/ui.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  TodoModel todo1 = TodoModel(todo: 'task 1', isDone: false);
  TodoModel todo2 = TodoModel(todo: 'task 2', isDone: true);
  List<TodoModel> todoList = List.empty(growable: true);
  List<TodoModel> filteredTodoList = List.empty(growable: true);

  late Box<TodoList> box;

  @override
  void initState() {
    super.initState();
    try {
      // Get the already-opened box from Hive
      box = Hive.box<TodoList>('todo_list_box');

      // Load existing todos from Hive, or use defaults if empty
      if (box.containsKey('todos')) {
        TodoList? savedTodos = box.get('todos');
        if (savedTodos != null) {
          todoList = savedTodos.items;
          filteredTodoList = List.from(todoList);
          setState(() {});
          return;
        }
      }
    } catch (e) {
      print('Error accessing Hive box: $e');
    }

    // Initialize with default todos if no saved data
    todoList.add(todo1);
    todoList.add(todo2);
    filteredTodoList = List.from(todoList);
    box.put('todos', TodoList(items: todoList));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: colorScheme.surface,
        title: Text(
          "My Daily Tasks",
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        // centerTitle: true,
        actions: [
          IconButton(
            onPressed: clearWholeTodoList,
            icon: const Icon(
              Icons.delete_sweep_outlined,
              color: Colors.redAccent,
            ),
            tooltip: "Clear All",
          ),
          MenuAnchorButton(menuItems: [
            {
              "Sort Z-A": () {
                setState(() {
                  todoList.sort((a, b) => (a.todo ?? '').compareTo(b.todo ?? ''));
                  filteredTodoList = List.from(todoList);
                  box.put('todos', TodoList(items: todoList));
                });
              }
            },
            {
              "Sort A-Z": () {
                setState(() {
                  todoList.sort((a, b) => (b.todo ?? '').compareTo(a.todo ?? ''));
                  filteredTodoList = List.from(todoList);
                  box.put('todos', TodoList(items: todoList));
                });
              }
            },
            {
              "Sort by created time" : () {
                setState(() {
                  todoList.sort((a, b) => (a.createdTime ?? DateTime(0)).compareTo(b.createdTime ?? DateTime(0)));
                  filteredTodoList = List.from(todoList);
                  box.put('todos', TodoList(items: todoList));
                });
              }
            },
            {
              "Toggle Theme": () {
                themeController.toggleTheme();
              }
            },
            {
              "Settings": () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return SettingsPage();
                    },
                  ),
                );
              }
            },
          ]),
        ],
      ),

      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Manage your time",
                    style: TextStyle(
                      fontSize: 14,
                      color: colorScheme.onSurface.withValues(alpha: 0.5),
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "You have ${todoList.where((t) => !t.isDone).length} pending tasks",
                    style: TextStyle(
                      fontSize: 16,
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  ElevatedButton(onPressed: () {
                    NotificationService().showNotification(
                      title: 'Test Notification',
                      body: 'It works!',
                    );
                  }, child: Text("Show Notification"))
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: SearchWidget(
                onSearch: (results) {
                  setState(() {
                    filteredTodoList = results;
                  });
                },
              ),
            ),
            const SizedBox(height: 16),
            Expanded(child: BuildlistviewWidget(list: filteredTodoList)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) {
                return AddTodoPage(onTodoSubmit: onTodoSubmit);
              },
            ),
          );
        },
        label: Text(
          "Add Task",
          style: TextStyle(
            color: themeController.isDarkMode ? Colors.black : Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        icon: Icon(
          Icons.add,
          color: themeController.isDarkMode ? Colors.black : Colors.white,
        ),
        backgroundColor: colorScheme.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  void clearWholeTodoList() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Clear all tasks?',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'This will permanently delete all your todos. Are you sure you want to proceed?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                if (todoList.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Nothing to delete"),
                      duration: Duration(seconds: 2),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  Navigator.pop(context);
                  return;
                }
                setState(() {
                  todoList.clear();
                  filteredTodoList.clear();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("All tasks cleared"),
                      duration: Duration(seconds: 2),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  box.put('todos', TodoList(items: todoList));
                  Navigator.pop(context);
                });
              },
              child: const Text(
                'Clear All',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void onTodoSubmit(String todoTitle, String description, DateTime? dueDate) {
    setState(() {
      if (todoTitle.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Todo cannot be empty!"),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      TodoModel todo = TodoModel(
        todo: todoTitle,
        description: description,
        isDone: false,
        dueDate: dueDate,
      );
      todoList.add(todo);
      filteredTodoList = List.from(todoList);
      box.put('todos', TodoList(items: todoList));
    });
  }
}
