import 'package:bodyguard_protector/utils/app_utils.dart';
import 'package:flutter/material.dart';

class GradientBackgroundWidget extends StatelessWidget {
  final double width;
  final double height;
  final Widget child;

  const GradientBackgroundWidget({
    super.key,
    this.width = 100.0,
    this.height = 100.0,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: true,
      left: true,
      right: true,
      bottom: false,
      child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
              gradient: LinearGradient(
                  colors: [
                    AppColors.gradientStart,
                    AppColors.gradientEnd,
                  ],
                  begin: const FractionalOffset(1.0, 0.5),
                  end: const FractionalOffset(0.5, 1.0),
                  stops: const [0.0, 1.0],
                  tileMode: TileMode.clamp)),
          child: child),
    );
  }
}
