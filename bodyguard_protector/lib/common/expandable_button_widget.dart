import 'package:bodyguard_protector/utils/app_utils.dart';
import 'package:flutter/material.dart';

class ExpandableButtonList extends StatefulWidget {
  const ExpandableButtonList({super.key});

  @override
  ExpandableButtonListState createState() => ExpandableButtonListState();
}

class ExpandableButtonListState extends State<ExpandableButtonList> {
  int expandedIndex = -1;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 3,
      itemBuilder: (context, index) {
        return ExpansionTile(
          title: Text(AppStrings.selectTime, style: const TextStyle(fontWeight: FontWeight.normal, fontSize: 16)),
          onExpansionChanged: (isExpanded) {
            setState(() {
              if (isExpanded) {
                expandedIndex = index;
              } else {
                expandedIndex = -1;
              }
            });
          },
          initiallyExpanded: index == expandedIndex,
          children: [
            ListTile(
              title: const Text(
                "04:00",
                style: TextStyle(
                  fontWeight: FontWeight.normal,
                  fontSize: 16,
                  color: Colors.black,
                ),
              ),
              trailing: Switch(
                value: true, // Replace with the actual value
                onChanged: (value) {
                  // Handle toggle button change
                },
              ),
            ),
            const SizedBox(
              height: 10,
            ),
            ListTile(
              title: const Text(
                "05:00",
                style: TextStyle(
                  fontWeight: FontWeight.normal,
                  fontSize: 16,
                  color: Colors.black,
                ),
              ),
              trailing: Switch(
                value: true,
                onChanged: (value) {
                  // Handle toggle button change
                },
              ),
            ),
            const SizedBox(
              height: 10,
            ),
          ],
        );
      },
    );
  }
}
