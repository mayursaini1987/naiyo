import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/services/current_location_service.dart';
import 'package:naiyo/core/services/google_places_service.dart';
import 'package:naiyo/features/consumer/home/data/models/location_suggestion.dart';

/// Result returned when a user selects and resolves an address in [PlacesAddressSearchSheet].
typedef SelectedPlaceResult = ({
  LocationSuggestion suggestion,
  PlaceDetails details,
});

/// Renders Google Places predictions with attribution and optional distance metadata.
class PlacesPredictionsList extends StatelessWidget {
  const PlacesPredictionsList({
    super.key,
    required this.suggestions,
    required this.onSelect,
    this.isBusy = false,
    this.shrinkWrap = false,
  });

  final List<LocationSuggestion> suggestions;
  final ValueChanged<LocationSuggestion> onSelect;
  final bool isBusy;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    if (suggestions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'SUGGESTED ADDRESSES',
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.7,
                  color: AppColorConstants.textSecondary,
                ),
              ),
            ),
            if (suggestions.any((item) => item.isGooglePlace))
              Text(
                'Powered by Google',
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  color: AppColorConstants.textSecondary,
                ),
              ),
          ],
        ),
        SizedBox(height: 6.h),
        ListView.separated(
          shrinkWrap: shrinkWrap,
          physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
          itemCount: suggestions.length,
          separatorBuilder: (_, _) =>
              const Divider(height: 1, color: AppColorConstants.border),
          itemBuilder: (context, index) {
            final item = suggestions[index];
            return InkWell(
              borderRadius: BorderRadius.circular(10.r),
              onTap: isBusy ? null : () => onSelect(item),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 4.w),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 2.h),
                      child: Icon(
                        Icons.location_on_outlined,
                        size: 18.r,
                        color: AppColorConstants.primary,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: AppFontSizes.body.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColorConstants.textPrimary,
                            ),
                          ),
                          if (item.address.isNotEmpty) ...[
                            SizedBox(height: 2.h),
                            Text(
                              item.address,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: AppFontSizes.caption.sp,
                                color: AppColorConstants.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (item.distanceMeters != null) ...[
                      SizedBox(width: 8.w),
                      Text(
                        formatPlaceDistance(item.distanceMeters!),
                        style: TextStyle(
                          fontSize: AppFontSizes.caption.sp,
                          color: AppColorConstants.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Formats a meter distance into compact meters (`m`) or kilometers (`km`).
String formatPlaceDistance(int meters) {
  if (meters < 1000) return '$meters m';
  return '${(meters / 1000).toStringAsFixed(1)} km';
}

/// Opens a modal bottom sheet to search an Indian address via backend Google Places
/// and returns its resolved [PlaceDetails] (coordinates + structured address).
Future<SelectedPlaceResult?> showPlacesAddressSearchSheet(
  BuildContext context, {
  required GooglePlacesService placesService,
  LocationCoordinates? biasCoordinates,
  String title = 'Search Salon Address',
  String hintText = 'Search building, street, locality, or PIN...',
}) {
  return showModalBottomSheet<SelectedPlaceResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColorConstants.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
    ),
    builder: (_) => _PlacesAddressSearchSheet(
      placesService: placesService,
      biasCoordinates: biasCoordinates,
      title: title,
      hintText: hintText,
    ),
  );
}

class _PlacesAddressSearchSheet extends StatefulWidget {
  const _PlacesAddressSearchSheet({
    required this.placesService,
    required this.biasCoordinates,
    required this.title,
    required this.hintText,
  });

  final GooglePlacesService placesService;
  final LocationCoordinates? biasCoordinates;
  final String title;
  final String hintText;

  @override
  State<_PlacesAddressSearchSheet> createState() =>
      _PlacesAddressSearchSheetState();
}

class _PlacesAddressSearchSheetState extends State<_PlacesAddressSearchSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _debounce;
  int _searchSeq = 0;
  List<LocationSuggestion> _suggestions = const [];
  bool _isSearching = false;
  bool _isResolving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    final trimmed = value.trim();
    final seq = ++_searchSeq;

    if (trimmed.length < 2) {
      if (trimmed.isEmpty) {
        widget.placesService.resetSessionToken();
      }
      setState(() {
        _isSearching = false;
        _errorMessage = null;
        _suggestions = const [];
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _errorMessage = null;
    });

    _debounce = Timer(
      const Duration(milliseconds: 300),
      () => _runSearch(trimmed, seq: seq),
    );
  }

  Future<void> _runSearch(String query, {required int seq}) async {
    try {
      final results = await widget.placesService.autocomplete(
        query,
        biasCoordinates: widget.biasCoordinates,
      );
      if (!mounted || seq != _searchSeq) return;
      setState(() {
        _isSearching = false;
        _suggestions = results;
      });
    } on GooglePlacesException catch (e) {
      if (!mounted || seq != _searchSeq) return;
      setState(() {
        _isSearching = false;
        _suggestions = const [];
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted || seq != _searchSeq) return;
      setState(() {
        _isSearching = false;
        _suggestions = const [];
        _errorMessage = 'Unable to search addresses right now.';
      });
    }
  }

  Future<void> _onSelectSuggestion(LocationSuggestion suggestion) async {
    final placeId = suggestion.placeId?.trim() ?? '';
    if (placeId.isEmpty || _isResolving) return;

    setState(() {
      _isResolving = true;
      _errorMessage = null;
    });

    try {
      final details = await widget.placesService.fetchPlaceDetails(placeId);
      if (!mounted) return;
      Navigator.of(context).pop((suggestion: suggestion, details: details));
    } on GooglePlacesException catch (e) {
      if (!mounted) return;
      setState(() {
        _isResolving = false;
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isResolving = false;
        _errorMessage = 'Unable to load details for that address.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final sheetHeight = (MediaQuery.of(context).size.height * 0.72).clamp(
      340.0,
      620.0,
    );

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 16.h + bottomInset),
        child: SizedBox(
          height: sheetHeight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColorConstants.border,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              SizedBox(height: 14.h),
              Text(
                widget.title,
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _searchCtrl,
                autofocus: true,
                onChanged: _onQueryChanged,
                textInputAction: TextInputAction.search,
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  color: AppColorConstants.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: widget.hintText,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear address search',
                          onPressed: () {
                            _searchCtrl.clear();
                            _onQueryChanged('');
                          },
                          icon: const Icon(Icons.close_rounded),
                        )
                      : null,
                ),
              ),
              if (_isSearching || _isResolving) ...[
                SizedBox(height: 8.h),
                const LinearProgressIndicator(
                  minHeight: 2,
                  color: AppColorConstants.primary,
                  backgroundColor: AppColorConstants.border,
                ),
              ],
              if (_errorMessage != null) ...[
                SizedBox(height: 10.h),
                Text(
                  _errorMessage!,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    color: AppColorConstants.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              SizedBox(height: 12.h),
              Expanded(
                child: _suggestions.isEmpty
                    ? Center(
                        child: Text(
                          _isSearching
                              ? 'Searching addresses...'
                              : _searchCtrl.text.trim().length < 2
                              ? 'Type at least 2 characters to search Indian addresses.'
                              : 'No matching addresses found.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: AppFontSizes.body.sp,
                            color: AppColorConstants.textSecondary,
                          ),
                        ),
                      )
                    : SingleChildScrollView(
                        child: PlacesPredictionsList(
                          suggestions: _suggestions,
                          isBusy: _isResolving,
                          shrinkWrap: true,
                          onSelect: _onSelectSuggestion,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
