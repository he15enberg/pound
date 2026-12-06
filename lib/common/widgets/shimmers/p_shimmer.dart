import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../../core/theme/p_tokens.dart';

/// Loading placeholder box.
class PShimmer extends StatelessWidget {
  const PShimmer({super.key, required this.width, required this.height, this.radius = PRadius.md});

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Shimmer.fromColors(
      baseColor: p.surface1,
      highlightColor: p.surface3,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(color: p.surface1, borderRadius: BorderRadius.circular(radius)),
      ),
    );
  }
}
