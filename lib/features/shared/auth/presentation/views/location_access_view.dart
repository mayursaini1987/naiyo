import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/shared/auth/presentation/controllers/auth_controller.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/auth_widgets.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/location_access_illustration.dart';

/// Prompts the user to grant location access or enter their location manually.
class LocationAccessView extends GetView<AuthController> {
  const LocationAccessView({super.key});

  bool get _returnResult {
    final args = Get.arguments;
    return args is Map && args['returnResult'] == true;
  }

  @override
  Widget build(BuildContext context) {
    final returnResult = _returnResult;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Obx(
                    () => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (returnResult && Navigator.of(context).canPop()) ...[
                          const SizedBox(height: 16),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: AuthBackButton(
                              onTap: () => Get.back<void>(),
                            ),
                          ),
                        ],
                        const Spacer(flex: 3),
                        const SizedBox(
                          height: 240,
                          child: Center(
                            child: LocationAccessIllustration(),
                          ),
                        ),
                        const SizedBox(height: 36),
                        const Text(
                          'What is Your Location?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: AppFontSizes.pageTitle,
                            fontWeight: FontWeight.w700,
                            color: AuthViewPalette.textDark,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'We need to know your location in order to suggest\nnearby services.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: AppFontSizes.body,
                            color: AuthViewPalette.textGrey,
                            height: 1.45,
                          ),
                        ),
                        if (controller.errorMessage.value != null) ...[
                          const SizedBox(height: 16),
                          Text(
                            controller.errorMessage.value!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: AppFontSizes.label,
                              color: Colors.redAccent,
                            ),
                          ),
                        ],
                        const SizedBox(height: 36),
                        AuthPrimaryButton(
                          label: 'Allow Location Access',
                          isLoading: controller.isLoading.value,
                          onPressed: () => controller.allowLocationAccess(
                            returnResult: returnResult,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Center(
                          child: TextButton(
                            onPressed: controller.isLoading.value
                                ? null
                                : () => _openManualLocationSheet(
                                      context,
                                      returnResult: returnResult,
                                    ),
                            style: TextButton.styleFrom(
                              foregroundColor: AuthViewPalette.primaryCoral,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                            ),
                            child: const Text(
                              'Enter Location Manually',
                              style: TextStyle(
                                fontSize: AppFontSizes.bodyLarge,
                                fontWeight: FontWeight.w500,
                                color: AuthViewPalette.primaryCoral,
                              ),
                            ),
                          ),
                        ),
                        const Spacer(flex: 2),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _openManualLocationSheet(
    BuildContext context, {
    required bool returnResult,
  }) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ManualLocationSheet(
        initialLocation: controller.cityController.text.trim(),
      ),
    );

    if (selected != null && selected.trim().isNotEmpty) {
      await controller.submitManualLocation(
        selected,
        returnResult: returnResult,
      );
    }
  }
}

class _ManualLocationSheet extends StatefulWidget {
  const _ManualLocationSheet({required this.initialLocation});

  final String initialLocation;

  @override
  State<_ManualLocationSheet> createState() => _ManualLocationSheetState();
}

class _ManualLocationSheetState extends State<_ManualLocationSheet> {
  static const List<String> _suggestedAreas = [
    'SoHo, New York',
    'Midtown, New York',
    'Williamsburg, Brooklyn',
    'Chelsea, New York',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _locationController;

  @override
  void initState() {
    super.initState();
    _locationController = TextEditingController(text: widget.initialLocation);
  }

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  void _confirm() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(_locationController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 20, 24, 24 + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AuthViewPalette.borderGrey,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Enter Your Location',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppFontSizes.titleLarge,
                fontWeight: FontWeight.w700,
                color: AuthViewPalette.textDark,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _locationController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _confirm(),
              style: authInputTextStyle,
              decoration: authInputDecoration(
                hintText: 'e.g. SoHo, New York',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your city or neighborhood';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _suggestedAreas.map((area) {
                return ActionChip(
                  label: Text(
                    area,
                    style: const TextStyle(
                      fontSize: AppFontSizes.caption,
                      color: AuthViewPalette.textDark,
                    ),
                  ),
                  backgroundColor: const Color(0xFFFDF2F1),
                  side: const BorderSide(color: AuthViewPalette.borderGrey),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  onPressed: () {
                    _locationController.text = area;
                    _locationController.selection = TextSelection.collapsed(
                      offset: area.length,
                    );
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 22),
            AuthPrimaryButton(
              label: 'Confirm Location',
              isLoading: false,
              onPressed: _confirm,
            ),
          ],
        ),
      ),
    );
  }
}
