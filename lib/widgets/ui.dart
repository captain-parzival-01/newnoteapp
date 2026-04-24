import 'package:flutter/material.dart';

// Reusable Label Widget
class FieldLabel extends StatelessWidget {
  final String label;
  const FieldLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: Color(0xFF4A56C0), // Royal Blue color from your image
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
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFEBEBF2), // The light grey field color
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextField(
        autofocus: isFocused,
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.black38),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(16),
        ),
      ),
    );
  }
}
