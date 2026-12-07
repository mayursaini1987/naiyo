import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Bottom sheet allowing the user to refine nearby studios by rating and availability.
class StudioFilterSheet extends StatefulWidget {
  const StudioFilterSheet({
    super.key,
    required this.initialMinRating,
    required this.initialOnlyOpenNow,
    required this.onApply,
    required this.onReset,
  });

  final double initialMinRating;
  final bool initialOnlyOpenNow;
  final void Function(double minRating, bool onlyOpenNow) onApply;
  final VoidCallback onReset;

  @override
  State<StudioFilterSheet> createState() => _StudioFilterSheetState();
}

class _StudioFilterSheetState extends State<StudioFilterSheet> {
  late double _minRating;
  late bool _onlyOpenNow;

  @override
  void initState() {
    super.initState();
    _minRating = widget.initialMinRating;
    _onlyOpenNow = widget.initialOnlyOpenNow;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Text(
                  'Filter Studios',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontFamilyFallback: ['Times New Roman', 'serif'],
                    fontSize: AppFontSizes.titleLarge,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.espresso,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    widget.onReset();
                    Navigator.of(context).pop();
                  },
                  child: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Minimum Rating',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColorConstants.espresso,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [0.0, 4.5, 4.8].map((rating) {
                final selected = _minRating == rating;
                final label = rating == 0.0 ? 'Any' : '$rating+ ★';
                return ChoiceChip(
                  label: Text(label),
                  selected: selected,
                  onSelected: (_) => setState(() => _minRating = rating),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Open now only',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColorConstants.espresso,
                ),
              ),
              value: _onlyOpenNow,
              onChanged: (value) => setState(() => _onlyOpenNow = value),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                widget.onApply(_minRating, _onlyOpenNow);
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColorConstants.espresso,
                foregroundColor: AppColorConstants.white,
              ),
              child: const Text('Apply Filters'),
            ),
          ],
        ),
      ),
    );
  }
}
