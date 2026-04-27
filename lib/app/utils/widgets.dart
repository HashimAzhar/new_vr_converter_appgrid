import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class AssetImageContainer extends StatelessWidget {
  String img;
  VoidCallback ontap;
  AssetImageContainer({super.key, required this.img, required this.ontap});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: ontap,
        child: Container(
          decoration: const BoxDecoration(),
          child: CachedNetworkImage(
            imageUrl: img,
            fit: BoxFit.fill,
          ),
        ),
      ),
    );
  }
}

class Dots extends StatelessWidget {
  bool isoutlined;
  Dots({super.key, required this.isoutlined});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 10,
      width: 10,
      decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isoutlined ? Colors.white : Colors.black,
          border: Border.all(color: isoutlined ? Colors.white : Colors.white)),
    );
  }
}

/// A simple gradient button that replaces the abandoned gradient_widgets package.
class GradientButton extends StatelessWidget {
  final Widget child;
  final Gradient gradient;
  final VoidCallback? callback;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;

  const GradientButton({
    super.key,
    required this.child,
    required this.gradient,
    this.callback,
    this.borderRadius = const BorderRadius.all(Radius.circular(40)),
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: callback,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          gradient: callback != null
              ? gradient
              : const LinearGradient(
                  colors: [Color(0xffDADADA), Color(0xffBABEC3)],
                ),
          borderRadius: borderRadius,
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

/// Mirrors the Gradients helper from the old gradient_widgets package.
class Gradients {
  static LinearGradient buildGradient(
    AlignmentGeometry begin,
    AlignmentGeometry end,
    List<Color> colors,
  ) {
    return LinearGradient(begin: begin, end: end, colors: colors);
  }
}
