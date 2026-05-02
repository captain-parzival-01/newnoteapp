import 'package:flutter/material.dart';

// Reusable Label Widget
class FieldLabel extends StatelessWidget {
  final String label;
  const FieldLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Text(
      label,
      style: TextStyle(
        color: colorScheme.primary,
        fontWeight: FontWeight.bold,
        fontSize: 14,
        letterSpacing: 1.1,
      ),
    );
  }
}

// Reusable Styled TextField
class CustomTextField extends StatelessWidget {
  final String hint;
  final int maxLines;
  final TextEditingController controller;
  final bool isFocused;

  const CustomTextField({
    required this.hint,
    required this.maxLines,
    required this.controller,
    this.isFocused = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceVariant.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextField(
        autofocus: isFocused,
        controller: controller,
        maxLines: maxLines,
        style: TextStyle(color: colorScheme.onSurface),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: colorScheme.onSurface.withOpacity(0.4)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(16),
        ),
      ),
    );
  }
}

class PopUpMenuButton extends StatefulWidget {
  final List<Map<String, VoidCallback>> menuItems;
  PopUpMenuButton({Key? key, required this.menuItems}) : super(key: key);

  @override
  _PopUpMenuButtonState createState() => _PopUpMenuButtonState();
}

class _PopUpMenuButtonState extends State<PopUpMenuButton> {
  String? selectedItem;

  @override
  Widget build(BuildContext context) {
    return Container(
      child: PopupMenuButton<String>(
        onSelected: (String item) {
          setState(() {
            selectedItem = item;
          });
        },
        itemBuilder: (BuildContext context) {
          return widget.menuItems.map((item) {
            return PopupMenuItem<String>(
              value: item.keys.first,
              onTap: item.values.first,
              child: Text(item.keys.first),
            );
          }).toList();
        },
      ),
    );
  }
}

class MenuAnchorButton extends StatefulWidget {
  final List<Map<String, VoidCallback>> menuItems;
  MenuAnchorButton({Key? key, required this.menuItems}) : super(key: key);

  @override
  _MenuAnchorButtonState createState() => _MenuAnchorButtonState();
}

class _MenuAnchorButtonState extends State<MenuAnchorButton> {
  String? selectedMenu;

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      builder: (context, controller, child) {
        return IconButton(
          onPressed: () {
            if (controller.isOpen) {
              controller.close();
            } else {
              controller.open();
            }
          },
          icon: Icon(Icons.more_vert),
          tooltip: "Show Menu",
        );
      },
      menuChildren: widget.menuItems.map((item) {
        return MenuItemButton(
          onPressed: () {
            item.values.first();
            setState(() {
              selectedMenu = item.keys.first;
            });
          },
          style: MenuItemButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.onPrimary,
          ),
          child: Text(item.keys.first),
        );
      }).toList(),
    );
  }
}
