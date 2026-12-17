import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/services/current_location_service.dart';
import 'package:naiyo/core/services/google_places_service.dart';
import 'package:naiyo/core/widgets/places_autocomplete_sheet.dart';
import 'package:naiyo/features/consumer/home/data/models/location_suggestion.dart';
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
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Obx(
                    () => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (returnResult && Navigator.of(context).canPop()) ...[
                          SizedBox(height: 16.h),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: AuthBackButton(
                              onTap: () => Get.back<void>(),
                            ),
                          ),
                        ],
                        const Spacer(flex: 3),
                        SizedBox(
                          height: 240.h,
                          child: const Center(
                            child: LocationAccessIllustration(),
                          ),
                        ),
                        SizedBox(height: 36.h),
                        Text(
                          'What is Your Location?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: AppFontSizes.heading.sp,
                            fontWeight: FontWeight.w700,
                            color: AuthViewPalette.textDark,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          'We need to know your location in order to suggest\nnearby services.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: AppFontSizes.body.sp,
                            color: AuthViewPalette.textGrey,
                            height: 1.45,
                          ),
                        ),
                        if (controller.errorMessage.value != null) ...[
                          SizedBox(height: 16.h),
                          Text(
                            controller.errorMessage.value!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: AppFontSizes.body.sp,
                              color: Colors.redAccent,
                            ),
                          ),
                        ],
                        SizedBox(height: 36.h),
                        AuthPrimaryButton(
                          label: 'Allow Location Access',
                          isLoading: controller.isLoading.value,
                          onPressed: () => _handleAutoDetectLocation(
                            context,
                            returnResult: returnResult,
                          ),
                        ),
                        SizedBox(height: 22.h),
                        Center(
                          child: TextButton(
                            onPressed: controller.isLoading.value
                                ? null
                                : () => _openLocationSheet(
                                      context,
                                      returnResult: returnResult,
                                      detectedOptions:
                                          controller.detectedLocations.toList(),
                                      showDetectedListInitially: false,
                                    ),
                            style: TextButton.styleFrom(
                              foregroundColor: AuthViewPalette.primaryCoral,
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 8.h,
                              ),
                            ),
                            child: Text(
                              'Enter Location Manually',
                              style: TextStyle(
                                fontSize: AppFontSizes.body.sp,
                                fontWeight: FontWeight.w500,
                                color: AuthViewPalette.primaryCoral,
                              ),
                            ),
                          ),
                        ),
                        const Spacer(flex: 2),
                        SizedBox(height: 16.h),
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

  Future<void> _handleAutoDetectLocation(
    BuildContext context, {
    required bool returnResult,
  }) async {
    final options = await controller.detectCurrentLocationOptions();
    if (options == null || options.isEmpty || !context.mounted) return;

    await _openLocationSheet(
      context,
      returnResult: returnResult,
      detectedOptions: options,
      showDetectedListInitially: true,
    );
  }

  Future<void> _openLocationSheet(
    BuildContext context, {
    required bool returnResult,
    required List<DetectedLocationOption> detectedOptions,
    required bool showDetectedListInitially,
  }) async {
    final selected = await showModalBottomSheet<
      ({
        String location,
        bool preserveGpsCoordinates,
        LocationCoordinates? coordinates,
      })
    >(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => _LocationPickerSheet(
        initialLocation: controller.cityController.text.trim(),
        detectedOptions: detectedOptions,
        showDetectedListInitially: showDetectedListInitially,
      ),
    );

    if (selected != null && selected.location.trim().isNotEmpty) {
      final normalized = selected.location.trim().toLowerCase();
      final matchesDetected = detectedOptions.any(
        (option) => option.value.trim().toLowerCase() == normalized,
      );
      await controller.submitManualLocation(
        selected.location,
        returnResult: returnResult,
        preserveGpsCoordinates:
            selected.preserveGpsCoordinates || matchesDetected,
        coordinates: selected.coordinates,
      );
    }
  }
}

class _LocationPickerSheet extends StatefulWidget {
  const _LocationPickerSheet({
    required this.initialLocation,
    required this.detectedOptions,
    required this.showDetectedListInitially,
  });

  final String initialLocation;
  final List<DetectedLocationOption> detectedOptions;
  final bool showDetectedListInitially;

  @override
  State<_LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<_LocationPickerSheet> {
  final _formKey = GlobalKey<FormState>();
  late bool _showingDetectedList;
  late final TextEditingController _locationController;
  Timer? _placesDebounce;
  int _placesSearchSeq = 0;
  List<LocationSuggestion> _predictions = const [];
  bool _isSearchingPlaces = false;
  bool _isResolvingPlace = false;
  String? _placesError;

  @override
  void initState() {
    super.initState();
    _showingDetectedList =
        widget.showDetectedListInitially && widget.detectedOptions.isNotEmpty;
    _locationController = TextEditingController(
      text: _showingDetectedList ? '' : widget.initialLocation,
    );
  }

  @override
  void dispose() {
    _placesDebounce?.cancel();
    _locationController.dispose();
    super.dispose();
  }

  void _selectDetectedOption(DetectedLocationOption option) {
    _placesDebounce?.cancel();
    _locationController.text = option.value;
    _locationController.selection = TextSelection.collapsed(
      offset: option.value.length,
    );
    setState(() {
      _showingDetectedList = false;
      _predictions = const [];
      _placesError = null;
    });
  }

  void _onLocationChanged(String value) {
    if (!Get.isRegistered<GooglePlacesService>()) return;
    final placesService = Get.find<GooglePlacesService>();
    _placesDebounce?.cancel();
    final trimmed = value.trim();
    final seq = ++_placesSearchSeq;

    if (trimmed.length < 2) {
      if (trimmed.isEmpty) {
        placesService.resetSessionToken();
      }
      setState(() {
        _isSearchingPlaces = false;
        _placesError = null;
        _predictions = const [];
      });
      return;
    }

    setState(() {
      _isSearchingPlaces = true;
      _placesError = null;
    });

    _placesDebounce = Timer(
      const Duration(milliseconds: 300),
      () => _searchPlaces(placesService, trimmed, seq: seq),
    );
  }

  Future<void> _searchPlaces(
    GooglePlacesService placesService,
    String query, {
    required int seq,
  }) async {
    final bias = Get.isRegistered<CurrentLocationService>()
        ? Get.find<CurrentLocationService>().rememberedCoordinates
        : null;
    try {
      final results = await placesService.autocomplete(
        query,
        biasCoordinates: bias,
      );
      if (!mounted || seq != _placesSearchSeq) return;
      setState(() {
        _isSearchingPlaces = false;
        _predictions = results;
      });
    } on GooglePlacesException catch (e) {
      if (!mounted || seq != _placesSearchSeq) return;
      setState(() {
        _isSearchingPlaces = false;
        _predictions = const [];
        _placesError = e.message;
      });
    } catch (_) {
      if (!mounted || seq != _placesSearchSeq) return;
      setState(() {
        _isSearchingPlaces = false;
        _predictions = const [];
      });
    }
  }

  Future<void> _selectPlacePrediction(LocationSuggestion suggestion) async {
    final placeId = suggestion.placeId?.trim() ?? '';
    if (placeId.isEmpty || _isResolvingPlace) return;
    if (!Get.isRegistered<GooglePlacesService>()) return;

    setState(() {
      _isResolvingPlace = true;
      _placesError = null;
    });

    try {
      final coords = await Get.find<GooglePlacesService>()
          .fetchPlaceCoordinates(placeId);
      if (Get.isRegistered<CurrentLocationService>()) {
        await Get.find<CurrentLocationService>().rememberCoordinates(coords);
      }
      if (!mounted) return;
      Navigator.of(context).pop((
        location: suggestion.displayLabel,
        preserveGpsCoordinates: true,
        coordinates: coords,
      ));
    } on GooglePlacesException catch (e) {
      if (!mounted) return;
      setState(() {
        _isResolvingPlace = false;
        _placesError = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isResolvingPlace = false;
        _placesError = 'Could not resolve coordinates for this place.';
      });
    }
  }

  void _confirm() {
    if (_isResolvingPlace) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop((
      location: _locationController.text.trim(),
      preserveGpsCoordinates: false,
      coordinates: null,
    ));
  }

  IconData _iconForCategory(String category) {
    return switch (category) {
      'Street' => Icons.signpost_outlined,
      'Area' => Icons.map_outlined,
      'Locality' => Icons.location_city_outlined,
      _ => Icons.apartment_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24.w, 20.h, 24.w, 24.h + bottomInset),
      child: _showingDetectedList
          ? _buildDetectedChoicesList()
          : _buildLocationFieldForm(),
    );
  }

  Widget _buildDetectedChoicesList() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHandle(),
        SizedBox(height: 18.h),
        Text(
          'Select Your Location',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: AppFontSizes.heading.sp,
            fontWeight: FontWeight.w700,
            color: AuthViewPalette.textDark,
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          'Choose how you would like your detected location shown',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: AppFontSizes.caption.sp,
            color: AuthViewPalette.textGrey,
          ),
        ),
        SizedBox(height: 16.h),
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: 280.h),
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: widget.detectedOptions.length,
            separatorBuilder: (_, _) => SizedBox(height: 10.h),
            itemBuilder: (context, index) {
              final option = widget.detectedOptions[index];
              return Material(
                color: AppColorConstants.secondaryContainer,
                borderRadius: BorderRadius.circular(14.r),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14.r),
                  onTap: () => _selectDetectedOption(option),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 12.h,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: AuthViewPalette.borderGrey),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36.r,
                          height: 36.r,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Icon(
                            _iconForCategory(option.category),
                            size: 18.r,
                            color: AuthViewPalette.primaryCoral,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                option.value,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: AppFontSizes.body.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AuthViewPalette.textDark,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                option.category,
                                style: TextStyle(
                                  fontSize: AppFontSizes.caption.sp,
                                  color: AuthViewPalette.textGrey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 20.r,
                          color: AuthViewPalette.textGrey,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SizedBox(height: 14.h),
        Center(
          child: TextButton(
            onPressed: () => setState(() => _showingDetectedList = false),
            child: Text(
              'Enter Location Manually',
              style: TextStyle(
                fontSize: AppFontSizes.body.sp,
                fontWeight: FontWeight.w500,
                color: AuthViewPalette.primaryCoral,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLocationFieldForm() {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHandle(),
          SizedBox(height: 18.h),
          Text(
            'Enter Your Location',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppFontSizes.heading.sp,
              fontWeight: FontWeight.w700,
              color: AuthViewPalette.textDark,
            ),
          ),
          SizedBox(height: 16.h),
          TextFormField(
            controller: _locationController,
            autofocus: true,
            onChanged: _onLocationChanged,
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
          if (_isSearchingPlaces || _isResolvingPlace) ...[
            SizedBox(height: 8.h),
            const LinearProgressIndicator(
              minHeight: 2,
              color: AppColorConstants.primary,
              backgroundColor: AppColorConstants.border,
            ),
          ],
          if (_placesError != null) ...[
            SizedBox(height: 8.h),
            Text(
              _placesError!,
              style: TextStyle(
                fontSize: AppFontSizes.caption.sp,
                color: AppColorConstants.error,
              ),
            ),
          ],
          if (_predictions.isNotEmpty) ...[
            SizedBox(height: 12.h),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 220.h),
              child: SingleChildScrollView(
                child: PlacesPredictionsList(
                  suggestions: _predictions,
                  isBusy: _isResolvingPlace,
                  shrinkWrap: true,
                  onSelect: _selectPlacePrediction,
                ),
              ),
            ),
          ],
          if (widget.detectedOptions.isNotEmpty) ...[
            SizedBox(height: 10.h),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(() => _showingDetectedList = true),
                icon: Icon(
                  Icons.my_location_rounded,
                  size: 16.r,
                  color: AuthViewPalette.primaryCoral,
                ),
                label: Text(
                  'Choose from detected locations',
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    fontWeight: FontWeight.w500,
                    color: AuthViewPalette.primaryCoral,
                  ),
                ),
              ),
            ),
          ],
          SizedBox(height: 18.h),
          AuthPrimaryButton(
            label: 'Confirm Location',
            isLoading: false,
            onPressed: _confirm,
          ),
        ],
      ),
    );
  }

  Widget _buildHandle() {
    return Center(
      child: Container(
        width: 40.w,
        height: 4.h,
        decoration: BoxDecoration(
          color: AuthViewPalette.borderGrey,
          borderRadius: BorderRadius.circular(2.r),
        ),
      ),
    );
  }
}
