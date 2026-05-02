import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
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
  bool _pendingExpanded = true;
  bool _completedExpanded = false;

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

    // Filter tasks into pending and completed
    final pendingTasks = widget.list
        .where((todo) => !todo.isDone)
        .toList()
        .reversed
        .toList();
    final completedTasks = widget.list
        .where((todo) => todo.isDone)
        .toList()
        .reversed
        .toList();

    if (widget.list.isEmpty) {
      return SizedBox(
        width: double.infinity,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.task_alt_rounded,
                size: 64,
                color: colorScheme.onSurface.withValues(alpha: 0.15),
              ),
              const SizedBox(height: 16),
              Text(
                'No tasks yet',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface.withValues(alpha: 0.3),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tap + to add your first task',
                style: TextStyle(
                  fontSize: 14,
                  color: colorScheme.onSurface.withValues(alpha: 0.2),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          // --- Pending Tasks Section ---
          _buildSectionTile(
            context: context,
            title: 'Pending',
            count: pendingTasks.length,
            icon: Icons.pending_actions_rounded,
            iconColor: colorScheme.primary,
            isExpanded: _pendingExpanded,
            onExpansionChanged: (expanded) {
              setState(() => _pendingExpanded = expanded);
            },
            children: pendingTasks.isEmpty
                ? [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24.0),
                      child: Center(
                        child: Text(
                          'All caught up! 🎉',
                          style: TextStyle(
                            fontSize: 15,
                            color: colorScheme.onSurface.withValues(alpha: 0.4),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ]
                : pendingTasks
                      .map((todo) => _buildTaskTile(context, todo))
                      .toList(),
          ),

          const SizedBox(height: 8),

          // --- Completed Tasks Section ---
          _buildSectionTile(
            context: context,
            title: 'Completed',
            count: completedTasks.length,
            icon: Icons.check_circle_outline_rounded,
            iconColor: Colors.green,
            isExpanded: _completedExpanded,
            onExpansionChanged: (expanded) {
              setState(() => _completedExpanded = expanded);
            },
            children: completedTasks.isEmpty
                ? [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24.0),
                      child: Center(
                        child: Text(
                          'No completed tasks',
                          style: TextStyle(
                            fontSize: 15,
                            color: colorScheme.onSurface.withValues(alpha: 0.4),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ]
                : completedTasks
                      .map((todo) => _buildTaskTile(context, todo))
                      .toList(),
          ),

          // Bottom padding so FAB doesn't cover last item
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  /// Builds a styled collapsible section tile
  Widget _buildSectionTile({
    required BuildContext context,
    required String title,
    required int count,
    required IconData icon,
    required Color iconColor,
    required bool isExpanded,
    required ValueChanged<bool> onExpansionChanged,
    required List<Widget> children,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: colorScheme.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
        clipBehavior: Clip.hardEdge,
        child: Theme(
          // Remove the default divider line from ExpansionTile
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            initiallyExpanded: isExpanded,
            onExpansionChanged: onExpansionChanged,
            tilePadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 4,
            ),
            childrenPadding: EdgeInsets.zero,
            shape: const Border(),
            collapsedShape: const Border(),
            leading: Icon(icon, color: iconColor, size: 22),
            title: Row(
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: iconColor,
                    ),
                  ),
                ),
              ],
            ),
            children: children,
          ),
        ),
      ),
    );
  }

  /// Builds a single task tile (shared between pending and completed sections)
  Widget _buildTaskTile(BuildContext context, TodoModel todo) {
    final colorScheme = Theme.of(context).colorScheme;
    // Find the original index in the full list for delete/toggle operations
    final originalIndex = widget.list.indexOf(todo);
    String formatedDate = todo.dueDate != null ? DateFormat('dd MMM yyyy').format(todo.dueDate!) : '';
    String formatedTime = todo.dueDate != null ? DateFormat('jm').format(todo.dueDate!) : '';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: todo.isDone
              ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.3)
              : colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        clipBehavior: Clip.hardEdge,
        child: Slidable(
          key: ValueKey('${todo.todo}_${todo.isDone}_$originalIndex'),
          endActionPane: ActionPane(
            motion: const ScrollMotion(),
            extentRatio: .30,
            children: [
              SlidableAction(
                onPressed: (context) {
                  deleteListItem(originalIndex);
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
              borderRadius: BorderRadius.circular(14),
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
                    ? colorScheme.onSurface.withValues(alpha: 0.5)
                    : colorScheme.onSurface,
                fontWeight: FontWeight.bold,
                fontSize: 18,
                decoration: todo.isDone
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
              ),
              child: Text(todo.todo.toString()),
            ),
            subtitle: (todo.description != null && todo.description!.isNotEmpty) || todo.dueDate != null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (todo.description != null && todo.description!.isNotEmpty)
                        Text(
                          todo.description.toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            color: colorScheme.onSurface.withValues(alpha: 0.6),
                            decoration: todo.isDone
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                        ),
                      if (todo.dueDate != null && !todo.isDone)
                        Row(
                          children: [
                            Icon(
                              Icons.watch_later_outlined,
                              color:Colors.redAccent,
                              size: 16,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              "$formatedDate at $formatedTime",
                              style: TextStyle(
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                    ],
                  )
                : null,

            leading: IconButton(
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Icon(
                  todo.isDone ? Icons.check_circle : Icons.circle_outlined,
                  key: ValueKey(todo.isDone),
                  color: todo.isDone ? Colors.green : colorScheme.primary,
                ),
              ),
              onPressed: () {
                setState(() {
                  widget.list[originalIndex].isDone =
                      !widget.list[originalIndex].isDone;
                  box.put('todos', TodoList(items: widget.list));
                });
              },
            ),
          ),
        ),
      ),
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
