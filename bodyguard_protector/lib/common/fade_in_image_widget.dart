import 'package:flutter/material.dart';

class FadeInImageWidget extends StatelessWidget {
  final String imagePath;

  const FadeInImageWidget({super.key, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Future.delayed(const Duration(seconds: 1)), // Adjust the duration as needed
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return FadeTransition(
            opacity: const AlwaysStoppedAnimation(1.0),
            child: Image.asset(
              imagePath,
              width: MediaQuery.of(context).size.width / 2.5,
              height: MediaQuery.of(context).size.width / 2.5,
            ),
          );
        } else {
          return Container(
            width: MediaQuery.of(context).size.width / 2.5,
            height: MediaQuery.of(context).size.width / 2.5,
            color: Colors.transparent, // Placeholder color while loading
          );
        }
      },
    );
  }
}