import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/services/current_location_service.dart';
import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/core/services/profile_photo_picker_service.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/utils/auth_logger.dart';
import 'package:naiyo/core/utils/profile_validators.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/controllers/merchant_registration_controller.dart';
import 'package:naiyo/features/shared/auth/data/models/auth_user.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';
import 'package:naiyo/features/shared/auth/data/repository/auth_repository.dart';
import 'package:naiyo/features/shared/auth/data/services/remembered_credentials_storage.dart';

/// Purpose of the email verification code flow.
enum VerifyCodePurpose { signUp, forgotPassword }

/// Controller managing sign-in, role selection, permissions, and profile details.
class AuthController extends GetxController {
  AuthController({
    required this._repository,
    CurrentLocationService? currentLocationService,
    this._storageService,
  }) : _currentLocationService =
           currentLocationService ?? CurrentLocationService();

  static const String dummyLoginEmail = 'shashi.saini1948@gmail.com';
  static const String dummyLoginPassword = 'Welcome!123';

  final AuthRepository _repository;
  final CurrentLocationService _currentLocationService;
  final StorageService? _storageService;

  StorageService? get _storage =>
      _storageService ??
      (Get.isRegistered<StorageService>() ? Get.find<StorageService>() : null);

  final formKey = GlobalKey<FormState>();
  final signUpFormKey = GlobalKey<FormState>();
  final newPasswordFormKey = GlobalKey<FormState>();

  final phoneController = TextEditingController();
  final otpController = TextEditingController();
  final List<TextEditingController> otpBoxControllers = List.generate(
    4,
    (_) => TextEditingController(),
  );
  final nameController = TextEditingController();
  final emailController = TextEditingController(text: dummyLoginEmail);
  final passwordController = TextEditingController(text: dummyLoginPassword);
  final signUpEmailController = TextEditingController();
  final signUpPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final cityController = TextEditingController();
  final ageController = TextEditingController();

  final Rx<UserRole> selectedRole = UserRole.consumer.obs;
  final RxnString selectedGender = RxnString();
  final Rxn<PickedProfilePhoto> selectedProfilePhoto =
      Rxn<PickedProfilePhoto>();
  final RxnString profilePhotoUrl = RxnString();
  final RxBool removeProfilePhotoRequested = false.obs;
  final Rx<VerifyCodePurpose> verifyPurpose = VerifyCodePurpose.signUp.obs;
  final RxString verificationEmail = ''.obs;
  final RxBool isPasswordHidden = true.obs;
  final RxBool isNewPasswordHidden = true.obs;
  final RxBool isConfirmPasswordHidden = true.obs;
  final RxBool agreeToTerms = false.obs;
  final RxBool rememberMe = false.obs;
  final RxBool otpSent = false.obs;
  final RxBool isLoading = false.obs;
  final RxnString activeSocialProvider = RxnString();
  final RxnString errorMessage = RxnString();
  final RxnString statusMessage = RxnString();
  bool _isOnboardingComplete = false;

  final RxBool notificationsGranted = false.obs;
  final RxBool locationGranted = false.obs;
  final RxList<DetectedLocationOption> detectedLocations =
      <DetectedLocationOption>[].obs;

  String get displayVerificationEmail {
    final active = verificationEmail.value.trim();
    if (active.isNotEmpty) return active;
    final typed = emailController.text.trim();
    return typed.isNotEmpty ? typed : 'example@email.com';
  }

  String get enteredOtp =>
      otpBoxControllers.map((controller) => controller.text.trim()).join();

  void clearOtpFields() {
    for (final controller in otpBoxControllers) {
      controller.clear();
    }
    otpController.clear();
    errorMessage.value = null;
  }

  void syncOtpCode() {
    otpController.text = enteredOtp;
    if (errorMessage.value != null) {
      errorMessage.value = null;
    }
  }

  String get profileInitial {
    final trimmed = nameController.text.trim();
    return trimmed.isNotEmpty ? trimmed[0].toUpperCase() : 'N';
  }

  bool get hasCompleteMandatoryUserDetails =>
      ProfileValidators.hasAllMandatoryUserDetails(
        name: nameController.text,
        gender: selectedGender.value,
        age: ageController.text,
        city: cityController.text,
      );

  bool get shouldSkipUserDetailsForConsumer =>
      selectedRole.value == UserRole.consumer &&
      hasCompleteMandatoryUserDetails;

  bool get _shouldSkipMerchantRegistration {
    if (!Get.isRegistered<StorageService>()) return false;
    final storage = Get.find<StorageService>();
    if (storage.readBool(AppConstants.keyMerchantRejected) ?? false) {
      return false;
    }
    return (storage.readBool(AppConstants.keyMerchantUnderReview) ?? false) ||
        (storage.readBool(AppConstants.keyOnboardingComplete) ?? false) ||
        MerchantRegistrationController.hasCompletedMandatoryDetails(storage);
  }

  String get _merchantLandingRoute => _shouldSkipMerchantRegistration
      ? AppRoutes.merchantShell
      : AppRoutes.merchantRegistration;

  void clearError() {
    if (errorMessage.value != null) {
      errorMessage.value = null;
    }
  }

  void selectGender(String gender) {
    selectedGender.value = ProfileValidators.normalizeGender(gender);
    clearError();
  }

  void setSelectedProfilePhoto(PickedProfilePhoto photo) {
    selectedProfilePhoto.value = photo;
    removeProfilePhotoRequested.value = false;
    clearError();
  }

  void clearProfilePhoto() {
    selectedProfilePhoto.value = null;
    profilePhotoUrl.value = null;
    removeProfilePhotoRequested.value = true;
  }

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is String) {
      selectedRole.value = UserRole.fromString(arg);
    } else if (arg is UserRole) {
      selectedRole.value = arg;
    }
    _isOnboardingComplete =
        _storage?.readBool(AppConstants.keyOnboardingComplete) ?? false;
    _restoreRememberedCredentials(routeArgs: arg);
    _restoreRememberedLocation();
    _restoreRememberedDemographics();
    _syncRememberedPermissions();
    logAuth(
      'Login',
      'AuthController initialized | role=${selectedRole.value.storageValue}, rememberMe=${rememberMe.value}, args=$arg',
    );
  }

  void _restoreRememberedCredentials({
    Object? routeArgs,
    bool resetToDefaultsWhenEmpty = false,
  }) {
    final remembered = RememberedCredentialsStorage.read(_storage);
    if (remembered != null) {
      rememberMe.value = true;
      emailController.text = remembered.email;
      passwordController.text = remembered.password;
      if (routeArgs is! String &&
          routeArgs is! UserRole &&
          remembered.role != null) {
        selectedRole.value = remembered.role!;
      }
      return;
    }

    rememberMe.value = false;
    if (resetToDefaultsWhenEmpty) {
      emailController.text = dummyLoginEmail;
      passwordController.text = dummyLoginPassword;
    }
  }

  void _restoreRememberedDemographics() {
    if (!Get.isRegistered<StorageService>()) return;
    final storage = Get.find<StorageService>();
    if (nameController.text.trim().isEmpty) {
      final storedName = storage.readString(AppConstants.keyUserName)?.trim();
      if (storedName != null && storedName.isNotEmpty) {
        nameController.text = storedName;
      }
    }
    if (selectedGender.value == null) {
      selectedGender.value = ProfileValidators.normalizeGender(
        storage.readString(AppConstants.keyUserGender),
      );
    }
    if (ageController.text.trim().isEmpty) {
      final parsedAge = ProfileValidators.parseValidAge(
        storage.readString(AppConstants.keyUserAge),
      );
      if (parsedAge != null) {
        ageController.text = parsedAge.toString();
      }
    }
    if ((profilePhotoUrl.value == null || profilePhotoUrl.value!.isEmpty) &&
        !removeProfilePhotoRequested.value) {
      final storedPhoto = storage.readString(AppConstants.keyUserPhoto)?.trim();
      if (storedPhoto != null && storedPhoto.isNotEmpty) {
        profilePhotoUrl.value = storedPhoto;
      }
    }
  }

  void _restoreRememberedLocation() {
    if (cityController.text.trim().isNotEmpty) return;
    if (Get.isRegistered<StorageService>()) {
      final stored = Get.find<StorageService>()
          .readString(AppConstants.keyUserLocation)
          ?.trim();
      if (stored != null && stored.isNotEmpty) {
        cityController.text = stored;
      }
    }
  }

  Future<void> _syncRememberedPermissions() async {
    final notifStatus = await _repository.checkNotificationPermission();
    final locStatus = await _repository.checkLocationPermission();
    notificationsGranted.value = notifStatus == AppPermissionStatus.granted;
    locationGranted.value = locStatus == AppPermissionStatus.granted;
  }

  Future<void> _navigateAfterAuthSuccess(
    AuthUser user, {
    required String logTag,
    required String actionLabel,
    bool clearDummyEmailWhenMissing = false,
    bool clearRememberedEmailWhenMissing = false,
  }) async {
    selectedRole.value = user.role;
    _isOnboardingComplete = user.isOnboardingComplete;

    if (user.name != null && user.name!.trim().isNotEmpty) {
      nameController.text = user.name!.trim();
    } else if (nameController.text.trim().isEmpty &&
        Get.isRegistered<StorageService>()) {
      final storedName = Get.find<StorageService>()
          .readString(AppConstants.keyUserName)
          ?.trim();
      if (storedName != null && storedName.isNotEmpty) {
        nameController.text = storedName;
      }
    }
    if (user.email != null && user.email!.trim().isNotEmpty) {
      emailController.text = user.email!.trim();
    } else if (clearDummyEmailWhenMissing || clearRememberedEmailWhenMissing) {
      final currentEmail = emailController.text.trim();
      final rememberedEmail = RememberedCredentialsStorage.read(_storage)
          ?.email;
      final matchesDummy =
          clearDummyEmailWhenMissing && currentEmail == dummyLoginEmail;
      final matchesRemembered =
          clearRememberedEmailWhenMissing &&
          rememberedEmail != null &&
          currentEmail == rememberedEmail;
      if (matchesDummy || matchesRemembered) {
        emailController.clear();
      }
    }

    final userCity = user.city?.trim();
    if (userCity != null && userCity.isNotEmpty) {
      cityController.text = userCity;
    } else {
      _restoreRememberedLocation();
    }

    // On every login, detect the user's current location and keep it separate
    // from the profile's saved city. Home salon searches use this location.
    final currentLocation = await _resolveLoginCurrentLocation(
      profileCityFallback: cityController.text.trim(),
    );
    if (currentLocation != null && currentLocation.trim().isNotEmpty) {
      await _storage?.writeString(
        AppConstants.keyUserCurrentLocation,
        currentLocation.trim(),
      );
    }
    final resolvedUser = user.copyWith(currentLocation: currentLocation);

    final normalizedGender = ProfileValidators.normalizeGender(user.gender);
    if (normalizedGender != null) {
      selectedGender.value = normalizedGender;
    }
    if (user.age != null) {
      ageController.text = user.age!.toString();
    }
    if (user.profilePhotoUrl != null &&
        user.profilePhotoUrl!.trim().isNotEmpty) {
      profilePhotoUrl.value = user.profilePhotoUrl!.trim();
    }
    _restoreRememberedDemographics();

    if (user.role == UserRole.merchant && user.isMerchantProfileRejected) {
      Get.offAllNamed(AppRoutes.merchantRegistration);
      return;
    }

    if (user.role == UserRole.merchant &&
        (user.isMerchantProfileUnderReview || user.isOnboardingComplete)) {
      final storage = _storage;
      if (storage != null) {
        await storage.writeBool(
          MerchantRegistrationController.mandatoryDetailsCompleteStorageKey(
            storage,
          ),
          true,
        );
      }
      Get.offAllNamed(AppRoutes.merchantShell);
      return;
    }

    await _syncRememberedPermissions();
    final hasAllPermissions =
        notificationsGranted.value && locationGranted.value;

    final String nextRoute;
    Object? routeArgs;
    var offAll = false;

    if (!hasAllPermissions) {
      nextRoute = AppRoutes.permissions;
    } else if (!hasCompleteMandatoryUserDetails) {
      nextRoute = AppRoutes.userDetails;
    } else if (user.role == UserRole.merchant) {
      offAll = true;
      nextRoute = _merchantLandingRoute;
    } else {
      await _syncCompletedConsumerProfileIfNeeded();
      offAll = true;
      nextRoute = AppRoutes.customerShell;
      routeArgs = _customerHomeLocationArgs(
        resolvedUser.currentLocation ?? cityController.text.trim(),
      );
    }

    logAuth(
      logTag,
      '$actionLabel | userId=${user.id}, name=${user.name}, email=${user.email}, role=${user.role.storageValue}, permissionsGranted=$hasAllPermissions, currentLocation=${resolvedUser.currentLocation}, profileCity=${cityController.text.trim()} -> $nextRoute',
    );

    if (offAll) {
      Get.offAllNamed(nextRoute, arguments: routeArgs);
    } else {
      Get.toNamed(nextRoute, arguments: routeArgs);
    }
  }

  void selectRole(UserRole role) {
    final previous = selectedRole.value;
    selectedRole.value = role;
    logAuth(
      'Login',
      'Role changed | from=${previous.storageValue} -> to=${role.storageValue}',
    );
  }

  void togglePasswordVisibility() {
    isPasswordHidden.toggle();
  }

  void toggleNewPasswordVisibility() {
    isNewPasswordHidden.toggle();
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordHidden.toggle();
  }

  void clearNewPasswordFields() {
    newPasswordController.clear();
    confirmPasswordController.clear();
    isNewPasswordHidden.value = true;
    isConfirmPasswordHidden.value = true;
    errorMessage.value = null;
  }

  void toggleAgreeToTerms([bool? value]) {
    agreeToTerms.value = value ?? !agreeToTerms.value;
    if (agreeToTerms.value &&
        errorMessage.value == 'Please agree with Terms & Condition') {
      errorMessage.value = null;
    }
  }

  /// Updates the Remember Me preference and clears stored credentials when disabled.
  Future<void> toggleRememberMe([bool? value]) async {
    final next = value ?? !rememberMe.value;
    rememberMe.value = next;
    if (!next) {
      await RememberedCredentialsStorage.clear(_storage);
    }
  }

  void onSignUp() {
    errorMessage.value = null;
    statusMessage.value = null;
    logAuth(
      'Login',
      'Navigating to Sign Up | role=${selectedRole.value.storageValue}',
    );
    Get.toNamed(AppRoutes.signUp);
  }

  void openPhoneLogin() {
    errorMessage.value = null;
    otpSent.value = false;
    logAuth(
      'Login',
      'Navigating to Phone OTP login | role=${selectedRole.value.storageValue}',
    );
    Get.toNamed(AppRoutes.phoneLogin);
  }

  void onBackToSignIn() {
    errorMessage.value = null;
    statusMessage.value = null;
    logAuth(
      'Login',
      'Navigating back to Sign In | previousRoute=${Get.previousRoute}',
    );
    if (Get.previousRoute == AppRoutes.login) {
      Get.back<void>();
    } else {
      Get.offNamed(AppRoutes.login);
    }
  }

  Future<String?> onForgotPassword() async {
    if (isLoading.value) {
      logAuth(
        'ForgotPassword',
        'Ignored tap: auth request already in progress',
      );
      return null;
    }
    errorMessage.value = null;
    statusMessage.value = null;
    final email = emailController.text.trim();
    if (!GetUtils.isEmail(email)) {
      const message = 'Enter your email above to receive a verification code.';
      statusMessage.value = message;
      logAuth('ForgotPassword', 'Invalid email entered: "$email"');
      return message;
    }

    logAuth('ForgotPassword', 'Requesting verification code | email=$email');
    isLoading.value = true;
    final result = await _repository.sendEmailVerificationCode(email: email);
    isLoading.value = false;

    String? feedback;
    result.fold(
      onFailure: (failure) {
        errorMessage.value = failure.message;
        feedback = failure.message;
        logAuth('ForgotPassword', 'Failed | ${formatFailureForLog(failure)}');
      },
      onSuccess: (demoCode) {
        verificationEmail.value = email;
        verifyPurpose.value = VerifyCodePurpose.forgotPassword;
        clearOtpFields();
        if (demoCode != null) {
          statusMessage.value = 'Verification code sent (demo: $demoCode)';
        }
        logAuth(
          'ForgotPassword',
          'Code sent | email=$email, hasDemoCode=${demoCode != null} -> ${AppRoutes.verifyCode}',
        );
        Get.toNamed(AppRoutes.verifyCode);
      },
    );
    return feedback;
  }

  Future<void> signIn() async {
    if (isLoading.value) {
      logAuth('Login', 'Email sign-in ignored: request already in progress');
      return;
    }
    errorMessage.value = null;
    statusMessage.value = null;
    final email = emailController.text.trim();
    if (!(formKey.currentState?.validate() ?? false)) {
      logAuth(
        'Login',
        'Email sign-in form validation failed | email=$email, passwordLength=${passwordController.text.length}',
      );
      return;
    }

    logAuth(
      'Login',
      'Email sign-in started | email=$email, role=${selectedRole.value.storageValue}, rememberMe=${rememberMe.value}',
    );
    isLoading.value = true;
    final result = await _repository.signInWithEmail(
      email: email,
      password: passwordController.text,
      role: selectedRole.value,
      isSignUp: false,
    );
    isLoading.value = false;

    AuthUser? signedInUser;
    result.fold(
      onFailure: (failure) {
        errorMessage.value = failure.message;
        logAuth(
          'Login',
          'Email sign-in failed | ${formatFailureForLog(failure)}',
        );
      },
      onSuccess: (user) => signedInUser = user,
    );
    if (signedInUser != null) {
      if (rememberMe.value) {
        await RememberedCredentialsStorage.save(
          _storage,
          email: email,
          password: passwordController.text,
          role: signedInUser!.role,
        );
      } else {
        await RememberedCredentialsStorage.clear(_storage);
      }
      await _navigateAfterAuthSuccess(
        signedInUser!,
        logTag: 'Login',
        actionLabel: 'Email sign-in succeeded',
        clearDummyEmailWhenMissing: true,
      );
    }
  }

  Future<void> signUp() async {
    if (isLoading.value) {
      logAuth('SignUp', 'Sign-up ignored: request already in progress');
      return;
    }
    errorMessage.value = null;
    statusMessage.value = null;
    if (!(signUpFormKey.currentState?.validate() ?? false)) {
      logAuth(
        'SignUp',
        'Sign-up form validation failed | email=${signUpEmailController.text.trim()}',
      );
      return;
    }
    if (!agreeToTerms.value) {
      errorMessage.value = 'Please agree with Terms & Condition';
      logAuth('SignUp', 'Sign-up blocked: terms not agreed');
      return;
    }

    final email = signUpEmailController.text.trim();
    logAuth(
      'SignUp',
      'Sign-up verification started | email=$email, role=${selectedRole.value.storageValue}',
    );
    isLoading.value = true;
    final result = await _repository.sendEmailVerificationCode(email: email);
    isLoading.value = false;

    result.fold(
      onFailure: (failure) {
        errorMessage.value = failure.message;
        logAuth(
          'SignUp',
          'Verification code failed | ${formatFailureForLog(failure)}',
        );
      },
      onSuccess: (demoCode) {
        verificationEmail.value = email;
        verifyPurpose.value = VerifyCodePurpose.signUp;
        clearOtpFields();
        if (demoCode != null) {
          statusMessage.value = 'Verification code sent (demo: $demoCode)';
        }
        logAuth(
          'SignUp',
          'Verification code sent | email=$email, hasDemoCode=${demoCode != null} -> ${AppRoutes.verifyCode}',
        );
        Get.toNamed(AppRoutes.verifyCode);
      },
    );
  }

  Future<void> resendVerificationCode() async {
    if (isLoading.value) {
      logAuth('VerifyCode', 'Resend ignored: request already in progress');
      return;
    }
    errorMessage.value = null;
    final targetEmail = displayVerificationEmail;

    logAuth('VerifyCode', 'Resending verification code | email=$targetEmail');
    isLoading.value = true;
    final result = await _repository.sendEmailVerificationCode(
      email: targetEmail,
    );
    isLoading.value = false;

    result.fold(
      onFailure: (failure) {
        errorMessage.value = failure.message;
        logAuth(
          'VerifyCode',
          'Resend failed | ${formatFailureForLog(failure)}',
        );
      },
      onSuccess: (demoCode) {
        statusMessage.value = demoCode == null
            ? 'Verification code resent to $targetEmail'
            : 'Verification code resent to $targetEmail (demo: $demoCode)';
        logAuth(
          'VerifyCode',
          'Verification code resent | email=$targetEmail, hasDemoCode=${demoCode != null}',
        );
      },
    );
  }

  Future<void> verifyEmailCode() async {
    if (isLoading.value) {
      logAuth('VerifyCode', 'Verify ignored: request already in progress');
      return;
    }
    errorMessage.value = null;
    statusMessage.value = null;

    final code = enteredOtp;
    if (code.length < 4) {
      errorMessage.value = 'Please enter the 4-digit verification code.';
      logAuth('VerifyCode', 'Invalid OTP length (${code.length})');
      return;
    }

    final targetEmail = displayVerificationEmail;
    logAuth(
      'VerifyCode',
      'Verifying email code | email=$targetEmail, purpose=${verifyPurpose.value.name}',
    );
    isLoading.value = true;
    final verifyResult = await _repository.verifyEmailCode(
      email: targetEmail,
      code: code,
    );

    if (verifyResult.isFailure) {
      isLoading.value = false;
      verifyResult.fold(
        onFailure: (failure) {
          errorMessage.value = failure.message;
          logAuth(
            'VerifyCode',
            'Code verification failed | ${formatFailureForLog(failure)}',
          );
        },
        onSuccess: (_) {},
      );
      return;
    }

    if (verifyPurpose.value == VerifyCodePurpose.forgotPassword) {
      isLoading.value = false;
      clearNewPasswordFields();
      statusMessage.value = null;
      logAuth(
        'VerifyCode',
        'Code verified for password reset -> ${AppRoutes.newPassword}',
      );
      Get.toNamed(AppRoutes.newPassword);
      return;
    }

    logAuth(
      'VerifyCode',
      'Code verified for sign-up; creating account | email=$targetEmail, role=${selectedRole.value.storageValue}',
    );
    final signUpResult = await _repository.signInWithEmail(
      email: targetEmail,
      password: signUpPasswordController.text,
      role: selectedRole.value,
      isSignUp: true,
      name: nameController.text.trim(),
    );
    isLoading.value = false;

    AuthUser? createdUser;
    signUpResult.fold(
      onFailure: (failure) {
        errorMessage.value = failure.message;
        logAuth(
          'SignUp',
          'Account creation failed | ${formatFailureForLog(failure)}',
        );
      },
      onSuccess: (user) {
        emailController.text = targetEmail;
        createdUser = user;
      },
    );
    if (createdUser != null) {
      await _navigateAfterAuthSuccess(
        createdUser!,
        logTag: 'SignUp',
        actionLabel: 'Account created',
      );
    }
  }

  void onBackFromVerifyCode() => _navigateBackToAuthEntry();

  void onBackFromNewPassword() => _navigateBackToAuthEntry();

  void _navigateBackToAuthEntry() {
    errorMessage.value = null;
    if (Get.previousRoute.isNotEmpty) {
      Get.back<void>();
    } else {
      Get.offNamed(AppRoutes.login);
    }
  }

  Future<void> createNewPassword() async {
    if (isLoading.value) {
      logAuth('ResetPassword', 'Ignored tap: request already in progress');
      return;
    }
    errorMessage.value = null;
    statusMessage.value = null;
    if (!(newPasswordFormKey.currentState?.validate() ?? false)) {
      logAuth('ResetPassword', 'New password form validation failed');
      return;
    }

    final targetEmail = displayVerificationEmail;
    logAuth('ResetPassword', 'Resetting password | email=$targetEmail');
    isLoading.value = true;
    final result = await _repository.resetPassword(
      email: targetEmail,
      newPassword: newPasswordController.text,
    );
    isLoading.value = false;

    result.fold(
      onFailure: (failure) {
        errorMessage.value = failure.message;
        logAuth(
          'ResetPassword',
          'Reset failed | ${formatFailureForLog(failure)}',
        );
      },
      onSuccess: (_) {
        passwordController.clear();
        clearNewPasswordFields();
        clearOtpFields();
        statusMessage.value =
            'Password updated successfully. Sign in with your new password.';
        logAuth(
          'ResetPassword',
          'Password reset succeeded | email=$targetEmail -> ${AppRoutes.login}',
        );
        var poppedToLogin = false;
        Get.until((route) {
          if (route.settings.name == AppRoutes.login) {
            poppedToLogin = true;
            return true;
          }
          return route.isFirst;
        });
        if (!poppedToLogin) {
          Get.offNamed(AppRoutes.login);
        }
      },
    );
  }

  Future<void> onSocialSignIn(String provider) async {
    if (isLoading.value) {
      logAuth(
        'Login',
        'Social sign-in ignored ($provider): request already in progress',
      );
      return;
    }
    errorMessage.value = null;
    statusMessage.value = null;
    isLoading.value = true;
    activeSocialProvider.value = provider;
    logAuth(
      'Login',
      'Social sign-in started | provider=$provider, role=${selectedRole.value.storageValue}',
    );

    final result = await _repository.signInWithSocial(
      provider: provider,
      role: selectedRole.value,
    );
    isLoading.value = false;
    activeSocialProvider.value = null;

    AuthUser? socialUser;
    result.fold(
      onFailure: (failure) {
        if (failure is AuthCancelledFailure) {
          logAuth(
            'Login',
            'Social sign-in cancelled by user | provider=$provider, message=${failure.message}',
          );
          return;
        }
        errorMessage.value = failure.message;
        logAuth(
          'Login',
          'Social sign-in failed | provider=$provider, ${formatFailureForLog(failure)}',
        );
      },
      onSuccess: (user) => socialUser = user,
    );
    if (socialUser != null) {
      await _navigateAfterAuthSuccess(
        socialUser!,
        logTag: 'Login',
        actionLabel: 'Social sign-in succeeded ($provider)',
      );
    }
  }

  Future<void> signOut() async {
    if (isLoading.value) {
      logAuth('Logout', 'Sign-out ignored: request already in progress');
      return;
    }
    logAuth('Logout', 'Sign-out started');
    isLoading.value = true;
    final result = await _repository.signOut();
    isLoading.value = false;
    result.fold(
      onFailure: (failure) {
        errorMessage.value = failure.message;
        logAuth('Logout', 'Sign-out failed | ${formatFailureForLog(failure)}');
      },
      onSuccess: (_) {
        phoneController.clear();
        clearOtpFields();
        nameController.clear();
        signUpEmailController.clear();
        signUpPasswordController.clear();
        newPasswordController.clear();
        confirmPasswordController.clear();
        cityController.clear();
        ageController.clear();
        selectedRole.value = UserRole.consumer;
        selectedGender.value = null;
        selectedProfilePhoto.value = null;
        profilePhotoUrl.value = null;
        removeProfilePhotoRequested.value = false;
        verificationEmail.value = '';
        agreeToTerms.value = false;
        otpSent.value = false;
        _isOnboardingComplete = false;
        detectedLocations.clear();
        _currentLocationService.clearSessionMemory();
        _restoreRememberedCredentials(resetToDefaultsWhenEmpty: true);
        logAuth('Logout', 'Sign-out succeeded -> ${AppRoutes.login}');
        Get.offAllNamed(AppRoutes.login);
      },
    );
  }

  Future<void> sendOtp() async {
    errorMessage.value = null;
    isLoading.value = true;

    final rawPhone = phoneController.text.trim();
    final phone = rawPhone.isEmpty ? '9876543210' : rawPhone;
    logAuth(
      'PhoneLogin',
      'Sending OTP | phone=$phone, usingFallbackDefault=${rawPhone.isEmpty}',
    );
    final result = await _repository.sendOtp(phoneNumber: phone);

    isLoading.value = false;
    result.fold(
      onFailure: (failure) {
        errorMessage.value = failure.message;
        logAuth(
          'PhoneLogin',
          'Send OTP failed | phone=$phone, ${formatFailureForLog(failure)}',
        );
      },
      onSuccess: (demoCode) {
        otpSent.value = true;
        if (demoCode != null) {
          statusMessage.value = 'OTP sent (demo: $demoCode)';
        }
        logAuth(
          'PhoneLogin',
          'OTP sent | phone=$phone, hasDemoCode=${demoCode != null}',
        );
      },
    );
  }

  Future<void> verifyOtp() async {
    errorMessage.value = null;
    isLoading.value = true;

    final rawPhone = phoneController.text.trim();
    final rawOtp = otpController.text.trim();
    final phone = rawPhone.isEmpty ? '9876543210' : rawPhone;
    final otp = rawOtp.isEmpty ? '1234' : rawOtp;

    logAuth(
      'PhoneLogin',
      'Verifying OTP | phone=$phone, otpLength=${otp.length}, usingFallbackOtp=${rawOtp.isEmpty}, role=${selectedRole.value.storageValue}',
    );
    final result = await _repository.verifyOtp(
      phoneNumber: phone,
      otp: otp,
      role: selectedRole.value,
    );

    isLoading.value = false;
    AuthUser? otpUser;
    result.fold(
      onFailure: (failure) {
        errorMessage.value = failure.message;
        logAuth(
          'PhoneLogin',
          'Verify OTP failed | phone=$phone, ${formatFailureForLog(failure)}',
        );
      },
      onSuccess: (user) => otpUser = user,
    );
    if (otpUser != null) {
      await _navigateAfterAuthSuccess(
        otpUser!,
        logTag: 'PhoneLogin',
        actionLabel: 'Verify OTP succeeded',
        clearDummyEmailWhenMissing: true,
        clearRememberedEmailWhenMissing: true,
      );
    }
  }

  Future<void> requestNotifications() async {
    if (notificationsGranted.value) return;
    final current = await _repository.checkNotificationPermission();
    if (current == AppPermissionStatus.granted) {
      notificationsGranted.value = true;
      return;
    }
    final result = await _repository.requestNotificationPermission();
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (status) {
        notificationsGranted.value = status == AppPermissionStatus.granted;
      },
    );
  }

  Future<void> requestLocation() async {
    if (locationGranted.value) return;
    final current = await _repository.checkLocationPermission();
    if (current == AppPermissionStatus.granted) {
      locationGranted.value = true;
      await _captureGpsCoordinatesSilently();
      return;
    }
    final result = await _repository.requestLocationPermission();
    var granted = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (status) {
        granted = status == AppPermissionStatus.granted;
        locationGranted.value = granted;
      },
    );
    if (granted) {
      await _captureGpsCoordinatesSilently();
    }
  }

  Future<void> _captureGpsCoordinatesSilently() async {
    if (!Get.isRegistered<ApiClient>() &&
        !_currentLocationService.skipPlatformChannel) {
      return;
    }
    try {
      await _currentLocationService.detectAndRememberCurrentLocation();
    } catch (_) {
      // Non-fatal: Home will resolve or prompt for location if GPS is unavailable.
    }
  }

  Future<void> _writeProfileCity(String location) async {
    final trimmed = location.trim();
    final storage = _storage;
    if (trimmed.isEmpty || storage == null) return;
    await storage.writeString(AppConstants.keyUserLocation, trimmed);
  }

  /// Resolves the user's current device location on login, falling back to the
  /// profile city when GPS/reverse-geocoding is unavailable.
  Future<String?> _resolveLoginCurrentLocation({
    String? profileCityFallback,
  }) async {
    final previousCurrent = _currentLocationService.rememberedLocation?.trim();
    final fallbackProfile = profileCityFallback?.trim();
    final fallback = (fallbackProfile != null && fallbackProfile.isNotEmpty)
        ? fallbackProfile
        : (previousCurrent != null && previousCurrent.isNotEmpty
              ? previousCurrent
              : null);

    try {
      final detected = await _currentLocationService
          .detectAndRememberCurrentLocation();
      final label = detected?.value.trim();
      if (label != null && label.isNotEmpty) {
        return label;
      }
    } catch (_) {
      // Fall through to a remembered/profile location when detection fails.
    }

    if (fallback == null) return null;
    final previousLabel = previousCurrent;
    final changed =
        previousLabel == null ||
        previousLabel.isEmpty ||
        previousLabel.toLowerCase() != fallback.toLowerCase();
    if (changed) {
      await _currentLocationService.clearRememberedCoordinates();
    }
    await _currentLocationService.rememberLocation(fallback);
    return fallback;
  }

  Future<String?> _ensureCurrentLocationForSession({
    String? fallbackLocation,
  }) async {
    final remembered = _currentLocationService.rememberedLocation?.trim();
    if (remembered != null && remembered.isNotEmpty) {
      return remembered;
    }
    return _resolveLoginCurrentLocation(profileCityFallback: fallbackLocation);
  }

  /// Requests location permission and returns multiple reverse-geocoded choices.
  Future<List<DetectedLocationOption>?> detectCurrentLocationOptions() async {
    if (isLoading.value) return null;
    errorMessage.value = null;
    isLoading.value = true;

    try {
      var permissionStatus = locationGranted.value
          ? AppPermissionStatus.granted
          : await _repository.checkLocationPermission();
      if (permissionStatus != AppPermissionStatus.granted) {
        final result = await _repository.requestLocationPermission();
        AppPermissionStatus? requested;
        result.fold(
          onFailure: (failure) => errorMessage.value = failure.message,
          onSuccess: (status) => requested = status,
        );
        if (requested == null) return null;
        permissionStatus = requested!;
      }

      if (permissionStatus != AppPermissionStatus.granted) {
        locationGranted.value = false;
        errorMessage.value =
            'Location permission denied. Please enter your location manually.';
        return null;
      }

      locationGranted.value = true;
      try {
        final options = await _currentLocationService
            .getCurrentLocationOptions();
        detectedLocations.assignAll(options);
        return options;
      } on LocationServicesDisabledException {
        errorMessage.value =
            'Turn on Location Services on your device and try again.';
        return null;
      } catch (_) {
        errorMessage.value = 'Could not detect your location. Check location settings and try again.';
        return null;
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> allowLocationAccess({bool returnResult = false}) async {
    final options = await detectCurrentLocationOptions();
    if (options == null || options.isEmpty) return;

    final preferred =
        CurrentLocationService.pickCurrentLocationOption(options) ??
        options.last;
    await _completeLocationSelection(
      preferred.value,
      returnResult: returnResult,
      preserveGpsCoordinates: true,
    );
  }

  Future<void> submitManualLocation(
    String location, {
    bool returnResult = false,
    bool preserveGpsCoordinates = false,
    LocationCoordinates? coordinates,
  }) async {
    if (isLoading.value) return;
    final trimmed = location.trim();
    if (trimmed.isEmpty) {
      errorMessage.value = 'Please enter your city or neighborhood.';
      return;
    }

    errorMessage.value = null;
    await _completeLocationSelection(
      trimmed,
      returnResult: returnResult,
      preserveGpsCoordinates: preserveGpsCoordinates,
      coordinates: coordinates,
    );
  }

  Future<void> _completeLocationSelection(
    String location, {
    required bool returnResult,
    bool preserveGpsCoordinates = false,
    LocationCoordinates? coordinates,
  }) async {
    cityController.text = location;
    await _writeProfileCity(location);
    if (!returnResult) {
      if (coordinates != null) {
        await _currentLocationService.rememberCoordinates(coordinates);
      } else if (!preserveGpsCoordinates) {
        final resolved = await _currentLocationService
            .resolveCoordinatesForAddress(location);
        if (resolved == null) {
          await _currentLocationService.clearRememberedCoordinates();
        }
      }
      await _currentLocationService.rememberLocation(location);
      await _storage?.writeString(
        AppConstants.keyUserCurrentLocation,
        location,
      );
    }
    if (returnResult) {
      Get.back<String>(result: location);
      return;
    }

    if (selectedRole.value == UserRole.merchant) {
      if (hasCompleteMandatoryUserDetails) {
        Get.offAllNamed(_merchantLandingRoute);
      } else {
        Get.toNamed(AppRoutes.userDetails);
      }
      return;
    }

    if (hasCompleteMandatoryUserDetails) {
      isLoading.value = true;
      await _syncCompletedConsumerProfileIfNeeded();
      isLoading.value = false;
    }
    Get.offAllNamed(
      AppRoutes.customerShell,
      arguments: _customerHomeLocationArgs(location, coordinates: coordinates),
    );
  }

  Map<String, dynamic> _customerHomeLocationArgs(
    String location, {
    LocationCoordinates? coordinates,
  }) {
    final trimmedLocation = location.trim();
    final rememberedLocation = _currentLocationService.rememberedLocation
        ?.trim();
    final coordinatesMatchLocation =
        coordinates != null ||
        trimmedLocation.isEmpty ||
        trimmedLocation.toLowerCase() == 'current location' ||
        (rememberedLocation != null &&
            rememberedLocation.isNotEmpty &&
            rememberedLocation.toLowerCase() == trimmedLocation.toLowerCase());
    final resolvedCoords =
        coordinates ??
        (coordinatesMatchLocation
            ? _currentLocationService.rememberedCoordinates
            : null);
    return <String, dynamic>{
      'location': trimmedLocation,
      if (resolvedCoords != null) 'latitude': resolvedCoords.latitude,
      if (resolvedCoords != null) 'longitude': resolvedCoords.longitude,
    };
  }

  /// Proceeds to User Details when mandatory inputs are missing, or skips directly
  /// to the role's next screen once all mandatory details are already filled.
  Future<void> continueFromPermissions() async {
    if (isLoading.value) return;
    errorMessage.value = null;
    if (!hasCompleteMandatoryUserDetails) {
      Get.toNamed(AppRoutes.userDetails);
      return;
    }
    if (selectedRole.value == UserRole.merchant) {
      Get.offAllNamed(_merchantLandingRoute);
      return;
    }
    await _navigateCompletedConsumerToHome();
  }

  /// Redirects a Consumer away from [AppRoutes.userDetails] when mandatory inputs
  /// are already filled.
  Future<void> redirectCompletedConsumerFromUserDetails() async {
    if (!shouldSkipUserDetailsForConsumer) return;
    await _navigateCompletedConsumerToHome();
  }

  Future<void> _navigateCompletedConsumerToHome() async {
    isLoading.value = true;
    await _syncCompletedConsumerProfileIfNeeded();
    final currentLocation = await _ensureCurrentLocationForSession(
      fallbackLocation: cityController.text.trim(),
    );
    isLoading.value = false;
    Get.offAllNamed(
      AppRoutes.customerShell,
      arguments: _customerHomeLocationArgs(
        currentLocation ?? cityController.text.trim(),
      ),
    );
  }

  Future<void> _syncCompletedConsumerProfileIfNeeded() async {
    if (selectedRole.value != UserRole.consumer ||
        _isOnboardingComplete ||
        !hasCompleteMandatoryUserDetails) {
      return;
    }
    final validGender = ProfileValidators.normalizeGender(
      selectedGender.value,
    )!;
    final validAge = ProfileValidators.parseValidAge(ageController.text)!;
    final location = cityController.text.trim();
    if (location.isNotEmpty) {
      await _writeProfileCity(location);
    }
    final result = await _repository.completeProfile(
      name: nameController.text.trim(),
      email: _profileEmailArg(),
      city: location,
      gender: validGender,
      age: validAge,
      profilePhotoUrl: profilePhotoUrl.value,
      profilePhoto: selectedProfilePhoto.value,
      removeProfilePhoto: removeProfilePhotoRequested.value,
    );
    result.fold(
      onFailure: (_) {},
      onSuccess: (user) {
        _isOnboardingComplete = user.isOnboardingComplete;
        profilePhotoUrl.value = user.profilePhotoUrl;
        selectedProfilePhoto.value = null;
        removeProfilePhotoRequested.value = false;
      },
    );
  }

  Future<void> submitUserDetails() async {
    if (isLoading.value) return;
    errorMessage.value = null;
    final nameError = ProfileValidators.validateFullName(nameController.text);
    if (nameError != null) {
      errorMessage.value = nameError;
      return;
    }
    final genderError = ProfileValidators.validateGender(selectedGender.value);
    if (genderError != null) {
      errorMessage.value = genderError;
      return;
    }
    final ageError = ProfileValidators.validateAgeText(ageController.text);
    if (ageError != null) {
      errorMessage.value = ageError;
      return;
    }
    final cityError = ProfileValidators.validateCityOrArea(cityController.text);
    if (cityError != null) {
      errorMessage.value = cityError;
      return;
    }

    final validGender = ProfileValidators.normalizeGender(
      selectedGender.value,
    )!;
    final validAge = ProfileValidators.parseValidAge(ageController.text)!;

    isLoading.value = true;
    final name = nameController.text.trim();
    final location = cityController.text.trim();
    await _writeProfileCity(location);
    final currentLocation = await _ensureCurrentLocationForSession(
      fallbackLocation: location,
    );
    final result = await _repository.completeProfile(
      name: name,
      email: _profileEmailArg(),
      city: location,
      gender: validGender,
      age: validAge,
      profilePhotoUrl: profilePhotoUrl.value,
      profilePhoto: selectedProfilePhoto.value,
      removeProfilePhoto: removeProfilePhotoRequested.value,
    );

    isLoading.value = false;
    final routeArgs = _customerHomeLocationArgs(currentLocation ?? location);
    result.fold(
      onFailure: (failure) {
        errorMessage.value = failure.message;
      },
      onSuccess: (user) {
        _isOnboardingComplete = user.isOnboardingComplete;
        profilePhotoUrl.value = user.profilePhotoUrl;
        selectedProfilePhoto.value = null;
        removeProfilePhotoRequested.value = false;
        if (user.role == UserRole.merchant) {
          Get.offAllNamed(_merchantLandingRoute);
        } else {
          Get.offAllNamed(AppRoutes.customerShell, arguments: routeArgs);
        }
      },
    );
  }

  String? _profileEmailArg() {
    final trimmed = emailController.text.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed == dummyLoginEmail && Get.isRegistered<StorageService>()) {
      final storedEmail = Get.find<StorageService>().readString(
        AppConstants.keyUserEmail,
      );
      if (storedEmail == null || storedEmail.isEmpty) {
        return null;
      }
    }
    return trimmed;
  }

  @override
  void onClose() {
    phoneController.dispose();
    otpController.dispose();
    for (final controller in otpBoxControllers) {
      controller.dispose();
    }
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    signUpEmailController.dispose();
    signUpPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    cityController.dispose();
    ageController.dispose();
    super.onClose();
  }
}
