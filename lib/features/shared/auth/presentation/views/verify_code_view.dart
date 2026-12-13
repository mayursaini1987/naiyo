import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/shared/auth/presentation/controllers/auth_controller.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/auth_widgets.dart';

/// Email 4-digit OTP verification screen matching the NAIYO auth flow theme.
class VerifyCodeView extends GetView<AuthController> {
  const VerifyCodeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 16.h),
                Align(
                  alignment: Alignment.centerLeft,
                  child: AuthBackButton(
                    onTap: controller.onBackFromVerifyCode,
                  ),
                ),
                SizedBox(height: 28.h),
                Text(
                  'Verify Code',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppFontSizes.heading.sp,
                    fontWeight: FontWeight.w700,
                    color: AuthViewPalette.textDark,
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  'Please enter the code we just sent to\nemail',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    color: AuthViewPalette.textGrey,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  controller.displayVerificationEmail,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    fontWeight: FontWeight.w500,
                    color: AuthViewPalette.primaryCoral,
                  ),
                ),
                SizedBox(height: 36.h),
                _OtpPinRow(
                  controllers: controller.otpBoxControllers,
                  hasError: controller.errorMessage.value != null,
                  onChanged: controller.syncOtpCode,
                  onCompleted: controller.verifyEmailCode,
                ),
                if (controller.errorMessage.value != null) ...[
                  SizedBox(height: 14.h),
                  Text(
                    controller.errorMessage.value!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      color: Colors.redAccent,
                    ),
                  ),
                ] else if (controller.statusMessage.value != null) ...[
                  SizedBox(height: 14.h),
                  Text(
                    controller.statusMessage.value!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      color: AppColorConstants.success,
                    ),
                  ),
                ],
                SizedBox(height: 36.h),
                Text(
                  "Didn't receive OTP?",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    color: AuthViewPalette.textGrey,
                  ),
                ),
                SizedBox(height: 6.h),
                Center(
                  child: GestureDetector(
                    onTap: controller.isLoading.value
                        ? null
                        : () async {
                            await controller.resendVerificationCode();
                            if (context.mounted &&
                                controller.statusMessage.value != null) {
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      controller.statusMessage.value!,
                                    ),
                                  ),
                                );
                            }
                          },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: 4.h,
                        horizontal: 8.w,
                      ),
                      child: Text(
                        'Resend code',
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
                          color: AuthViewPalette.primaryCoral,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                          decorationColor: AuthViewPalette.primaryCoral,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 32.h),
                AuthPrimaryButton(
                  label: 'Verify',
                  isLoading: controller.isLoading.value,
                  onPressed: () {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    controller.verifyEmailCode();
                  },
                ),
                SizedBox(height: 24.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OtpPinRow extends StatefulWidget {
  const _OtpPinRow({
    required this.controllers,
    required this.hasError,
    required this.onChanged,
    required this.onCompleted,
  });

  final List<TextEditingController> controllers;
  final bool hasError;
  final VoidCallback onChanged;
  final VoidCallback onCompleted;

  @override
  State<_OtpPinRow> createState() => _OtpPinRowState();
}

class _OtpPinRowState extends State<_OtpPinRow> {
  late final List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _focusNodes = List.generate(
      widget.controllers.length,
      (index) => FocusNode(
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.backspace &&
              widget.controllers[index].text.isEmpty &&
              index > 0) {
            widget.controllers[index - 1].clear();
            _focusNodes[index - 1].requestFocus();
            widget.onChanged();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
      ),
    );
  }

  @override
  void dispose() {
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _handleInputChanged(int index, String value) {
    final digitsOnly = value.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length > 1) {
      // Distribute pasted digits across boxes starting at index.
      for (var i = 0; i < digitsOnly.length && index + i < 4; i++) {
        widget.controllers[index + i].text = digitsOnly[i];
        widget.controllers[index + i].selection = const TextSelection.collapsed(
          offset: 1,
        );
      }
      final nextIndex = (index + digitsOnly.length).clamp(0, 3);
      if (index + digitsOnly.length >= 4) {
        _focusNodes[3].unfocus();
      } else {
        _focusNodes[nextIndex].requestFocus();
      }
      widget.onChanged();
      return;
    }

    if (digitsOnly != value) {
      widget.controllers[index].text = digitsOnly;
      widget.controllers[index].selection = TextSelection.collapsed(
        offset: digitsOnly.length,
      );
    }

    if (digitsOnly.length == 1) {
      if (index < _focusNodes.length - 1) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    }
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final errorBorderColor =
        widget.hasError ? Colors.redAccent : AuthViewPalette.borderGrey;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(widget.controllers.length, (index) {
        return Padding(
          padding: EdgeInsets.only(
            right: index < widget.controllers.length - 1 ? 14.w : 0,
          ),
          child: SizedBox(
            width: 58.w,
            height: 52.h,
            child: TextField(
              controller: widget.controllers[index],
              focusNode: _focusNodes[index],
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              textInputAction: index == widget.controllers.length - 1
                  ? TextInputAction.done
                  : TextInputAction.next,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: TextStyle(
                fontSize: AppFontSizes.heading.sp,
                fontWeight: FontWeight.w600,
                color: AuthViewPalette.textDark,
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: '-',
                hintStyle: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  color: AuthViewPalette.textGrey,
                  fontWeight: FontWeight.w500,
                ),
                contentPadding: EdgeInsets.zero,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: errorBorderColor, width: 1.r),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(
                    color: AuthViewPalette.primaryCoral,
                    width: 1.4.r,
                  ),
                ),
              ),
              onChanged: (value) => _handleInputChanged(index, value),
              onSubmitted: (_) {
                if (index == widget.controllers.length - 1) {
                  widget.onCompleted();
                }
              },
            ),
          ),
        );
      }),
    );
  }
}
