import 'package:flutter/material.dart';
import 'package:newnoteapp/main.dart';
import 'package:newnoteapp/widgets/ui.dart';
import 'package:date_field/date_field.dart';

class AddTodoPage extends StatefulWidget {
  final Function onTodoSubmit;

  AddTodoPage({Key? key, required this.onTodoSubmit}) : super(key: key);

  @override
  State<AddTodoPage> createState() => _AddTodoPageState();
}

class _AddTodoPageState extends State<AddTodoPage> {
  late TextEditingController todoInputController;

  late TextEditingController descriptionController;

  DateTime? _selectedDueDate;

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
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: colorScheme.onBackground,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Create New Task',
          style: TextStyle(
            color: colorScheme.onBackground,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // task title label
              const FieldLabel(label: "TASK TITLE"),

              const SizedBox(height: 12),

              // task title textfield
              CustomTextField(
                hint: "What needs to be done?",
                maxLines: 1,
                controller: todoInputController,
                isFocused: true,
              ),

              const SizedBox(height: 12),

              // description label
              const FieldLabel(label: 'DESCRIPTION'),

              const SizedBox(height: 12),

              // description textfield
              CustomTextField(
                hint: 'Add some details about this task...',
                maxLines: 6,
                controller: descriptionController,
              ),
              const SizedBox(height: 12),

              const FieldLabel(label: 'DUE DATE'),

              const SizedBox(height: 12),

              // due date textfield
              Row(
                children: [
                  Expanded(
                    child: DateTimeFormField(
                      decoration: InputDecoration(
                        // labelText: 'Enter Date',
                        hintText: 'Select a date',
                        hintStyle: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none
                        ),
                        fillColor: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                        // ,)
                      ),
                      mode: DateTimeFieldPickerMode.date,
                      initialPickerDateTime: DateTime.now().add(
                        const Duration(days: 1),
                      ),
                      onChanged: (DateTime? value) {
                        if (value != null) {
                          _selectedDueDate = DateTime(
                            value.year,
                            value.month,
                            value.day,
                            _selectedDueDate?.hour ?? DateTime.now().hour,
                            _selectedDueDate?.minute ?? DateTime.now().minute,
                          );
                        } else {
                          _selectedDueDate = null;
                        }
                      },
                    ),
                  ),
                  SizedBox(width: 6,),
                  Expanded(
                    child: DateTimeFormField(
                      decoration: InputDecoration(
                        // labelText: 'Enter Date',
                        hintText: 'Select a time',
                        hintStyle: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none
                        ),
                        fillColor: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                        // ,)
                      ),
                      mode: DateTimeFieldPickerMode.time,
                      initialPickerDateTime: DateTime.now().add(
                        const Duration(hours: 1),
                      ),
                      onChanged: (DateTime? value) {
                        if (value != null) {
                          _selectedDueDate = DateTime(
                            _selectedDueDate?.year ?? DateTime.now().year,
                            _selectedDueDate?.month ?? DateTime.now().month,
                            _selectedDueDate?.day ?? DateTime.now().day,
                            value.hour,
                            value.minute,
                          );
                        } else if (_selectedDueDate != null) {
                          _selectedDueDate = DateTime(
                            _selectedDueDate!.year,
                            _selectedDueDate!.month,
                            _selectedDueDate!.day,
                            9,
                            0,
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Row(
            children: [
              Expanded(
                child: _actionButton(
                  onPressed: () => Navigator.pop(context),
                  label: "Cancel",
                  color: colorScheme.surface,
                  textColor: colorScheme.primary,
                  hasBorder: true,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _actionButton(
                  onPressed: () {
                    widget.onTodoSubmit(
                      todoInputController.text,
                      descriptionController.text,
                      _selectedDueDate,
                    );
                    todoInputController.clear();
                    descriptionController.clear();
                    Navigator.pop(context);
                  },
                  label: "Create Task",
                  color: colorScheme.primary,
                  textColor: themeController.isDarkMode
                      ? Colors.black
                      : Colors
                            .white, // Matching user preference for black text on primary
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionButton({
    required VoidCallback onPressed,
    required String label,
    required Color color,
    required Color textColor,
    bool hasBorder = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: textColor,
        minimumSize: const Size(double.infinity, 60),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: hasBorder
              ? BorderSide(color: colorScheme.primary, width: 1.5)
              : BorderSide.none,
        ),
        elevation: 0,
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }
}
