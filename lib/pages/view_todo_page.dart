import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:date_field/date_field.dart';
import 'package:newnoteapp/database.dart';

class ViewTodoPage extends StatefulWidget {
  final TodoModel todo;
  const ViewTodoPage({super.key, required this.todo});

  @override
  _ViewTodoPageState createState() => _ViewTodoPageState();
}

class _ViewTodoPageState extends State<ViewTodoPage> {
  late Box<TodoList> box;
  late bool isDone;
  bool isEditing = false;
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  DateTime? _selectedDueDate;

  @override
  void initState() {
    super.initState();
    isDone = widget.todo.isDone;
    _titleController = TextEditingController(text: widget.todo.todo);
    _descriptionController = TextEditingController(
      text: widget.todo.description,
    );
    _selectedDueDate = widget.todo.dueDate;
    try {
      box = Hive.box<TodoList>('todo_list_box');
    } catch (e) {
      print('Error accessing Hive box: $e');
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _toggleStatus() {
    setState(() {
      isDone = !isDone;
      widget.todo.isDone = isDone;
      _saveToHive();
    });
  }

  void _saveToHive() {
    final savedTodos = box.get('todos');
    if (savedTodos != null) {
      box.put('todos', TodoList(items: savedTodos.items));
    }
  }

  void _saveEdits() {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Title cannot be empty"),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      widget.todo.todo = _titleController.text.trim();
      widget.todo.description = _descriptionController.text.trim();
      widget.todo.dueDate = _selectedDueDate;
      isEditing = false;
      _saveToHive();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Changes saved"),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _cancelEdits() {
    setState(() {
      _titleController.text = widget.todo.todo ?? "";
      _descriptionController.text = widget.todo.description ?? "";
      _selectedDueDate = widget.todo.dueDate;
      isEditing = false;
    });
  }

  void _deleteTodo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Todo?'),
        content: const Text('Are you sure you want to delete this todo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final savedTodos = box.get('todos');
              if (savedTodos != null) {
                savedTodos.items.removeWhere(
                  (item) =>
                      item.todo == widget.todo.todo &&
                      item.description == widget.todo.description,
                );
                box.put('todos', TodoList(items: savedTodos.items));
              }
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back to home
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        elevation: 0,
        title: Text(
          'Todo Details',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: colorScheme.onSurface,
            size: 20,
          ),
          onPressed: () {
            if (isEditing) {
              _cancelEdits();
              return;
            }
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: _deleteTodo,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              // Status Chip and Dates
              if (!isEditing)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isDone
                            ? Colors.green.withOpacity(0.1)
                            : Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isDone ? Icons.check_circle : Icons.pending,
                            size: 16,
                            color: isDone ? Colors.green : Colors.orange,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isDone ? "Completed" : "Pending",
                            style: TextStyle(
                              color: isDone ? Colors.green : Colors.orange,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (widget.todo.createdTime != null)
                          Row(
                            children: [
                              Icon(
                                Icons.access_time,
                                size: 14,
                                color: colorScheme.onSurface.withOpacity(0.6),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                "Created: ${DateFormat('MMM d, yyyy h:mm a').format(widget.todo.createdTime!)}",
                                style: TextStyle(
                                  color: colorScheme.onSurface.withOpacity(0.6),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              if (!isEditing) const SizedBox(height: 24),

              // Title
              if (isEditing)
                TextField(
                  controller: _titleController,
                  autofocus: true,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                  decoration: InputDecoration(
                    hintText: "Title",
                    hintStyle: TextStyle(
                      color: colorScheme.onSurface.withOpacity(0.3),
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                )
              else
                Text(
                  widget.todo.todo.toString(),
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                    letterSpacing: -0.5,
                  ),
                ),
              const SizedBox(height: 32),

              if (isEditing)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Due Date",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface.withOpacity(0.4),
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DateTimeFormField(
                            decoration: InputDecoration(
                              hintText: 'Select a date',
                              hintStyle: TextStyle(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurface.withValues(alpha: 0.5),
                              ),
                              filled: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                              fillColor: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest
                                  .withValues(alpha: 0.5),
                            ),
                            mode: DateTimeFieldPickerMode.date,
                            initialValue: _selectedDueDate,
                            onChanged: (DateTime? value) {
                              if (value != null) {
                                setState(() {
                                  _selectedDueDate = DateTime(
                                    value.year,
                                    value.month,
                                    value.day,
                                    _selectedDueDate?.hour ??
                                        DateTime.now().hour,
                                    _selectedDueDate?.minute ??
                                        DateTime.now().minute,
                                  );
                                });
                              } else {
                                setState(() {
                                  _selectedDueDate = null;
                                });
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: DateTimeFormField(
                            decoration: InputDecoration(
                              hintText: 'Select a time',
                              hintStyle: TextStyle(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurface.withValues(alpha: 0.5),
                              ),
                              filled: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                              fillColor: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest
                                  .withValues(alpha: 0.5),
                            ),
                            mode: DateTimeFieldPickerMode.time,
                            initialValue: _selectedDueDate,
                            onChanged: (DateTime? value) {
                              if (value != null) {
                                setState(() {
                                  _selectedDueDate = DateTime(
                                    _selectedDueDate?.year ??
                                        DateTime.now().year,
                                    _selectedDueDate?.month ??
                                        DateTime.now().month,
                                    _selectedDueDate?.day ?? DateTime.now().day,
                                    value.hour,
                                    value.minute,
                                  );
                                });
                              } else if (_selectedDueDate != null) {
                                setState(() {
                                  _selectedDueDate = DateTime(
                                    _selectedDueDate!.year,
                                    _selectedDueDate!.month,
                                    _selectedDueDate!.day,
                                    0,
                                    0,
                                  );
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              else if (widget.todo.dueDate != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4.0),
                  child: Row(
                    children: [
                      Icon(
                        Icons.event,
                        size: 24,
                        color: colorScheme.onSurface.withOpacity(0.6),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "Due: ${DateFormat('MMM d, yyyy h:mm a').format(widget.todo.dueDate!)}",
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 32),

              // Description Label
              Text(
                "Description",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface.withOpacity(0.4),
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 12),

              // Description Card / TextField
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: isEditing
                    ? TextField(
                        controller: _descriptionController,
                        maxLines: null,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.6,
                          color: colorScheme.onSurface,
                        ),
                        decoration: InputDecoration(
                          hintText: "Enter description...",
                          hintStyle: TextStyle(
                            color: colorScheme.onSurface.withOpacity(0.3),
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      )
                    : Text(
                        widget.todo.description?.toString() == "" ||
                                widget.todo.description == null
                            ? "No description provided for this task."
                            : widget.todo.description.toString(),
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.6,
                          color:
                              widget.todo.description?.toString() == "" ||
                                  widget.todo.description == null
                              ? colorScheme.onSurface.withOpacity(0.3)
                              : colorScheme.onSurface,
                        ),
                      ),
              ),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: _actionButton(
                  onPressed: isEditing ? _saveEdits : _toggleStatus,
                  label: isEditing
                      ? "Save Changes"
                      : (isDone ? "Mark Pending" : "Mark Done"),
                  color: isDone ? colorScheme.primary : Colors.orange,
                  textColor: colorScheme.onPrimary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 1,
                child: IconButton(
                  onPressed: isEditing
                      ? _cancelEdits
                      : () => setState(() => isEditing = true),
                  icon: isEditing
                      ? const Icon(Icons.cancel)
                      : const Icon(Icons.edit),
                  color: colorScheme.onSurface,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.surface,
                    foregroundColor: colorScheme.onSurface,
                    minimumSize: const Size(double.infinity, 60),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: !isEditing
                          ? BorderSide(color: colorScheme.primary, width: 1.5)
                          : BorderSide.none,
                    ),
                    elevation: 0,
                  ),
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
