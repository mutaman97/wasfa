import 'dart:ui';

import 'package:erx/app/app_theme.dart';
import 'package:erx/utils/svg_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class BackgroundBubbles extends StatelessWidget {
  const BackgroundBubbles({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Stack(
      children: [
        Positioned(
          left: -63,
          bottom: 35,
          child: SvgPicture.string(SvgStrings.leftBlob),
        ),
        Positioned(
          right: -34,
          top: 100,
          child: SvgPicture.string(SvgStrings.rightBlob),
        ),
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
          child: Container(color: colors.secondaryColor.withValues(alpha: 0.3)),
        ),
        Container(color: colors.primaryColor.withValues(alpha: 0.6)),
      ],
    );
  }
}
