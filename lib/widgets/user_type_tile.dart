import 'package:erx/app/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

class UserTypeTile extends StatelessWidget {
  const UserTypeTile({
    Key? key,
    required this.userType,
    required this.svgString,
    required this.isSelected,
  }) : super(key: key);
  final String userType;
  final String svgString;
  final bool isSelected;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: isSelected ? colors.territoryColor : Colors.transparent,
          width: 3,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(14),
      height: 168,
      width: 145,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          SvgPicture.string(svgString, height: 70),
          Text(
            userType,
            style: GoogleFonts.notoKufiArabic(
              fontSize: 19,
              color: colors.textDefaultColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
