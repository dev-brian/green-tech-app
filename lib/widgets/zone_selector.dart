import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/zone_status.dart';
import '../utils/colors.dart';

/// Chips para cambiar de zona
class ZoneSelector extends StatefulWidget {
  const ZoneSelector({
    super.key,
    required this.zones,
    required this.selectedId,
    required this.onSelected,
  });

  final Map<String, ZoneStatus> zones;
  final String selectedId;
  final ValueChanged<String> onSelected;

  @override
  State<ZoneSelector> createState() => _ZoneSelectorState();
}

class _ZoneSelectorState extends State<ZoneSelector> {
  final GlobalKey _selectedKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _scrollToSelected();
  }

  @override
  void didUpdateWidget(ZoneSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedId != widget.selectedId) _scrollToSelected();
  }

  void _scrollToSelected() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _selectedKey.currentContext;
      if (ctx == null) return;
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.5,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ids = widget.zones.keys.toList()..sort();
    if (ids.length < 2) return const SizedBox.shrink();

    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SizedBox(
        height: 48,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final id in ids)
                Padding(
                  key: id == widget.selectedId ? _selectedKey : ValueKey(id),
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      id,
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                        color:
                            id == widget.selectedId ? Colors.white : textColor,
                      ),
                    ),
                    selected: id == widget.selectedId,
                    showCheckmark: false,
                    selectedColor: AppColors.secondary,
                    backgroundColor: Colors.transparent,
                    side: BorderSide(
                      color: id == widget.selectedId
                          ? AppColors.secondary
                          : borderColor,
                      width: 1.5,
                    ),
                    shape: const StadiumBorder(),
                    onSelected: (_) => widget.onSelected(id),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
