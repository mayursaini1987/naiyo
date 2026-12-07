import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_owner/registration/data/repository/owner_registration_repository_impl.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Bottom sheet allowing the salon owner to toggle offered services before verification completes.
class EditServicesSheet extends StatefulWidget {
  const EditServicesSheet({
    super.key,
    required this.initialSelected,
    required this.onSave,
  });

  final List<String> initialSelected;
  final ValueChanged<List<String>> onSave;

  @override
  State<EditServicesSheet> createState() => _EditServicesSheetState();
}

class _EditServicesSheetState extends State<EditServicesSheet> {
  late final Set<String> _selected;

  @override
  void initState() {
    super.initState();
    _selected = Set<String>.from(widget.initialSelected);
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
            const Text(
              'Select Studio Services',
              style: TextStyle(
                fontFamily: 'Georgia',
                fontFamilyFallback: ['Times New Roman', 'serif'],
                fontSize: AppFontSizes.titleLarge,
                fontWeight: FontWeight.w700,
                color: AppColorConstants.espresso,
              ),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: SingleChildScrollView(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: OwnerRegistrationRepositoryImpl
                      .availableCatalog
                      .map((service) {
                    final active = _selected.contains(service);
                    return FilterChip(
                      label: Text(service),
                      selected: active,
                      onSelected: (checked) {
                        setState(() {
                          if (checked) {
                            _selected.add(service);
                          } else {
                            _selected.remove(service);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () {
                widget.onSave(_selected.toList());
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColorConstants.espresso,
                foregroundColor: AppColorConstants.white,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: Text('Save (${_selected.length})'),
            ),
          ],
        ),
      ),
    );
  }
}
