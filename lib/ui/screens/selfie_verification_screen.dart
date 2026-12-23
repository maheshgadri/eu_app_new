import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../common/constants.dart';
import '../../services/api_service.dart';
import '../../services/connectivity_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_states.dart';
import '../widgets/onboarding_progress.dart';

class SelfieVerificationScreen extends StatefulWidget {
  const SelfieVerificationScreen({super.key});

  @override
  State<SelfieVerificationScreen> createState() =>
      _SelfieVerificationScreenState();
}

class _SelfieVerificationScreenState extends State<SelfieVerificationScreen> {
  final ImagePicker _picker = ImagePicker();

  static const int maxAttempts = 7;

  File? _selfie;
  bool _loading = false;
  bool _underReview = false;
  bool onboarding = false;
  int userId = 1;
  int? attemptsLeft;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is Map) {
      userId = (arg['userId'] as int?) ?? 1;
      onboarding = arg['onboarding'] == true;
    } else {
      userId = arg is int ? arg : 1;
    }
    if (!_photoLoaded) {
      _photoLoaded = true;
      _loadMainPhoto();
    }
  }

  String? _mainPhotoUrl;
  bool _photoLoaded = false;

  Future<void> _loadMainPhoto() async {
    try {
      final res = await ApiService().get('/photos/$userId');
      final list = (res.data['photos'] as List?) ?? [];
      if (list.isNotEmpty) {
        list.sort((a, b) => (a['id'] as int).compareTo(b['id'] as int));
        if (mounted) {
          final url = pickPrimaryPhotoUrl(
            list.map((e) => e['photo_url']?.toString() ?? ''),
          );
          if (url.isNotEmpty) setState(() => _mainPhotoUrl = url);
        }
      }
    } catch (_) {}
  }

  void _changePhoto() {
    Navigator.pushReplacementNamed(
      context,
      '/upload',
      arguments: {'userId': userId, 'onboarding': true},
    );
  }

  void _goHome() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/feed',
      (_) => false,
      arguments: userId,
    );
  }

  Future<void> captureSelfie() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
      maxWidth: 1600,
      imageQuality: 80,
    );

    if (file != null) {
      setState(() {
        _selfie = File(file.path);
      });
    }
  }

  Future<void> verifySelfie() async {
    if (_selfie == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please capture a selfie first")),
      );
      return;
    }

    final connected = await ConnectivityService().checkConnection();
    if (!connected) {
      if (mounted) showOfflineSnackBar(context);
      return;
    }

    setState(() => _loading = true);

    try {
      final form = FormData.fromMap({
        "selfie": await MultipartFile.fromFile(_selfie!.path),
      });

      final res = await ApiService().postForm(
        "/photos/verify/$userId",
        form,
      );

      final data = res.data as Map;
      if (!mounted) return;
      setState(() {
        _loading = false;
        attemptsLeft = data["attempts_left"] as int?;
      });

      if (data["verified"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profile verified successfully")),
        );
        if (onboarding) {
          _goHome();
        } else {
          Navigator.pop(context, true);
        }
        return;
      }

      if (data["next_step"] == "manual_review") {
        setState(() => _underReview = true);
        return;
      }

      setState(() => _selfie = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(data["message"] ?? "Face not matched"),
          duration: const Duration(seconds: 6),
          action: onboarding
              ? SnackBarAction(
                  label: "Change photo",
                  textColor: AppColors.accent,
                  onPressed: _changePhoto,
                )
              : null,
        ),
      );
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      if (ConnectivityService.isNetworkError(e)) {
        showOfflineSnackBar(context);
      } else {
        final body = e.response?.data;
        final msg = body is Map
            ? (body["error"] ?? "Verification failed")
            : "Verification failed";
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg.toString())),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Verification failed")),
      );
    }
  }

  Widget _reviewView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: AppColors.creamDeep,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.hourglass_top_rounded,
                  size: 46,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                "Your profile is under review",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                  fontFamilyFallback: AppColors.serif,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              const Text(
                "We couldn't verify your selfie automatically. Our team will review it within 24 hours. Your profile becomes visible once approved.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textMuted,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _goHome,
                child: const Text("Continue to app"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_underReview) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text("Verification")),
        body: _reviewView(),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Selfie Verification")),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton.icon(
                onPressed: _loading ? null : captureSelfie,
                icon: const Icon(Icons.camera_alt_outlined),
                label: Text(_selfie == null ? "Take Selfie" : "Retake Selfie"),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _loading ? null : verifySelfie,
                child: _loading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Text("Verify Now"),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          if (onboarding) ...[
            const OnboardingProgress(
              step: 3,
              title: "Verify you’re real",
              subtitle:
                  "Take a quick live selfie to match your main profile photo.",
            ),
            const SizedBox(height: 16),
          ],

          if (_mainPhotoUrl != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      _mainPhotoUrl!,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 56,
                        height: 56,
                        color: AppColors.creamDeep,
                        child: const Icon(
                          Icons.person_outline,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      "Matched against your Main Photo",
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  if (onboarding)
                    TextButton(
                      onPressed: _changePhoto,
                      child: const Text("Change"),
                    ),
                ],
              ),
            ),

          const SizedBox(height: 16),

          Container(
            height: 280,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(23),
              child: _selfie == null
                  ? Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 165,
                          height: 210,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(
                              color: AppColors.accent.withValues(alpha: 0.7),
                              width: 2,
                            ),
                          ),
                        ),
                        const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.face_retouching_natural,
                              size: 46,
                              color: AppColors.primary,
                            ),
                            SizedBox(height: 10),
                            Text(
                              "Center your face inside the oval",
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  : Image.file(_selfie!, fit: BoxFit.cover, width: double.infinity),
            ),
          ),

          const SizedBox(height: 16),

          if (attemptsLeft != null) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ...List.generate(maxAttempts, (i) {
                  final used = i < (maxAttempts - attemptsLeft!);
                  return Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: used ? AppColors.primary : AppColors.creamDeep,
                      border: Border.all(color: AppColors.border),
                    ),
                  );
                }),
                const SizedBox(width: 8),
                Text(
                  "$attemptsLeft left",
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.creamDeep.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              "Tips: Good lighting • Look straight ahead • No sunglasses or masks",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}