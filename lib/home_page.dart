import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:newnoteapp/database.dart';
import 'package:newnoteapp/pages/add_todo_page.dart';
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
    return Scaffold(
      appBar: AppBar(
        title: Text("Simple Todo Test APP"),
        backgroundColor: Colors.lightBlue,
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: const Color.fromARGB(255, 230, 72, 9),
              ),
              child: IconButton(
                onPressed: () {
                  clearWholeTodoList();
                },
                icon: Icon(Icons.delete_outline, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: Column(
            children: [
              SizedBox(height: 8),
              SearchWidget(
                onSearch: (results) {
                  setState(() {
                    filteredTodoList = results;
                  });
                },
              ),
              SizedBox(height: 8),
              Expanded(
                child: Container(
                  
                  decoration: BoxDecoration(
                    border: Border.all(
                      width: 2.0,
                      color: Color.fromARGB(255, 12, 184, 78),
                    ),
                    // borderRadius: BorderRadius.all(Radius.circular(30))
                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: BuildlistviewWidget(list: filteredTodoList),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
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
        child: Icon(Icons.add, color: Colors.white),
        backgroundColor: Colors.lightBlue,
      ),
    );
  }

  void clearWholeTodoList() {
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
                if (todoList.isEmpty) {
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
                  todoList.clear();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("List cleared"),
                      duration: Duration(seconds: 2),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  box.put('todos', TodoList(items: todoList));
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

  void onTodoSubmit(String todoTitle, String description) {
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
      );
      todoList.add(todo);
      filteredTodoList = List.from(todoList);
      box.put('todos', TodoList(items: todoList));
    });
  }
}
