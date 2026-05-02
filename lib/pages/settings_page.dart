import 'package:date_field/date_field.dart';
import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  late DateTime _selectedStartTime;
  SettingsPage({Key? key}) : super(key: key){
    
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Settings"),
      ),
      body: Container(
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: Text("Day starts at : ")), 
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
                      // ,)
                    ),
                    mode: DateTimeFieldPickerMode.time,
                    onChanged: (DateTime? value) {
                     _selectedStartTime = value!;
                    },
                  ),
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}