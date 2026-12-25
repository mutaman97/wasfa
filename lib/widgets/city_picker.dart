import 'package:erx/app/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

Future<String?> showCityPicker({
  required BuildContext context,
  required List<String> cityKeys,
  required String Function(BuildContext, String) labelFor,
  String? selectedKey,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _CityPickerSheet(
      cityKeys: cityKeys,
      labelFor: labelFor,
      selectedKey: selectedKey,
    ),
  );
}

class _CityPickerSheet extends StatefulWidget {
  final List<String> cityKeys;
  final String Function(BuildContext, String) labelFor;
  final String? selectedKey;

  const _CityPickerSheet({
    required this.cityKeys,
    required this.labelFor,
    required this.selectedKey,
  });

  @override
  State<_CityPickerSheet> createState() => _CityPickerSheetState();
}

class _CityPickerSheetState extends State<_CityPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  late List<String> _filtered;

  @override
  void initState() {
    super.initState();
    _filtered = widget.cityKeys;
    _searchController.addListener(_onSearch);
  }

  void _onSearch() {
    final q = _searchController.text.trim().toLowerCase();
    setState(() {
      if (q.isEmpty) {
        _filtered = widget.cityKeys;
      } else {
        _filtered = widget.cityKeys.where((key) {
          final label = widget.labelFor(context, key).toLowerCase();
          return label.contains(q) || key.toLowerCase().contains(q);
        }).toList();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final media = MediaQuery.of(context);
    const topPad = 150.0;
    final bottomInset = media.viewInsets.bottom;
    final usable = media.size.height - topPad - bottomInset;

    return Padding(
      padding: EdgeInsets.only(top: topPad, bottom: bottomInset),
      child: Container(
        height: (media.size.height * 0.75).clamp(0.0, usable),
        decoration: BoxDecoration(
          color: colors.backgroundColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          children: [
            // Drag handle
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colors.textDefaultColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),

            // Search field
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                style: GoogleFonts.notoKufiArabic(
                  fontSize: 16,
                  color: colors.blackColor.withValues(alpha: 0.9),
                ),
                cursorColor: colors.territoryColor,
                decoration: InputDecoration(
                  hintText: 'Search for a city',
                  hintStyle: GoogleFonts.notoKufiArabic(
                    fontSize: 16,
                    color: colors.blackColor.withValues(alpha: 0.5),
                  ),
                  prefixIcon: Icon(Icons.search, color: colors.territoryColor),
                  filled: true,
                  fillColor: colors.inputGrey,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: colors.territoryColor,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // City list
            Expanded(
              child: _filtered.isEmpty
                  ? Center(
                      child: Text(
                        'No cities found',
                        style: GoogleFonts.notoKufiArabic(
                          color: colors.textDefaultColor,
                          fontSize: 18,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: _filtered.length,
                      itemBuilder: (context, index) {
                        final key = _filtered[index];
                        final isSelected = key == widget.selectedKey;
                        return ListTile(
                          title: Text(
                            widget.labelFor(context, key),
                            style: GoogleFonts.notoKufiArabic(
                              fontSize: 18,
                              fontWeight: isSelected
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: isSelected
                                  ? colors.territoryColor
                                  : colors.textDefaultColor,
                            ),
                          ),
                          trailing: isSelected
                              ? Icon(
                                  Icons.check_circle,
                                  color: colors.territoryColor,
                                )
                              : null,
                          onTap: () => Navigator.of(context).pop(key),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
