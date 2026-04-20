import 'package:flutter/material.dart';

class SearchWidget extends StatefulWidget {
  SearchWidget({Key? key}) : super(key: key);

  @override
  _SearchWidgetState createState() => _SearchWidgetState();
}

class _SearchWidgetState extends State<SearchWidget> {
  Color borderColor = Colors.blueAccent;
  double borderWidth = 2;
  TextEditingController searchController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 365,
          child: TextField(
            decoration: InputDecoration(
              hintText: "Search...",
              suffixIcon: Icon(Icons.search),
              // This defines the border style
              border: OutlineInputBorder(
                borderSide: BorderSide(
                  color: Colors.red, // Set the border color
                  width: borderWidth, // Set the border width
                ),
              ),
              // Optional: Sets the color when you are NOT clicking on the box
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: borderColor, width: borderWidth),
              ),
              // Optional: Sets the color when you ARE clicking on the box
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: borderColor, width: borderWidth),
              ),
              labelText: 'Search...',
            ),
          ),
        ),
      ],
    );
  }
}
