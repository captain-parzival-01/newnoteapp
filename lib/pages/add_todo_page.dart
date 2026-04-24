import 'package:flutter/material.dart';
import 'package:newnoteapp/widgets/ui.dart';

class AddTodoPage extends StatefulWidget {
  final Function onTodoSubmit;

  AddTodoPage({Key? key, required this.onTodoSubmit}) : super(key: key);

  @override
  State<AddTodoPage> createState() => _AddTodoPageState();
}

class _AddTodoPageState extends State<AddTodoPage> {
  late TextEditingController todoInputController;

  late TextEditingController descriptionController;

  @override
  void initState() {
    super.initState();
    todoInputController = TextEditingController();
    descriptionController = TextEditingController();
  }

  @override
  void dispose() {
    todoInputController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Add new Todo')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FieldLabel(label: "Todo Title"),

                  // ? todo text field 
                  CustomTextField(
                    hint: "What to do?",
                    maxLines: 1,
                    controller: todoInputController,
                    isFocused: true,
                  ),
                  SizedBox(height: 8),
                  FieldLabel(label: 'Todo description'),

                  // ? descriptio text field 
                  CustomTextField(
                    hint: 'Some details about the todo',
                    maxLines: 4,
                    controller: descriptionController,
                  ),
                ],
              ),
              SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(width: 2, color: Colors.red),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: MaterialButton(
                      onPressed: () {
                        todoInputController.clear();
                        descriptionController.clear();
                        Navigator.pop(context);
                      },
                      child: Text('Cancel', style: TextStyle()),
                    ),
                  ),
                  SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(width: 2, color: Colors.green),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: MaterialButton(
                      onPressed: () {
                        widget.onTodoSubmit(
                          todoInputController.text,
                          descriptionController.text,
                        );
                        todoInputController.clear();
                        descriptionController.clear();
                        Navigator.pop(context);
                      },
                      child: Text('Submit'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
