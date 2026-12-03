import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import '../../services/api_service.dart';
import '../../common/constants.dart';

class SelfieVerificationScreen extends StatefulWidget {
  @override
  _SelfieVerificationScreenState createState() =>
      _SelfieVerificationScreenState();
}

class _SelfieVerificationScreenState
    extends State<SelfieVerificationScreen> {
  final ImagePicker _picker = ImagePicker();

  static const int maxAttempts = 7;

  File? _selfie;
  bool _loading = false;
  bool _underReview = false;
  bool onboarding = false; // true when coming from the Google sign-in flow
  int userId = 1;
  int? attemptsLeft; // known after the first server response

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

  String? _mainPhotoUrl; // the photo your selfie is compared against
  bool _photoLoaded = false;

  Future<void> _loadMainPhoto() async {
    try {
      final res = await ApiService().get('/photos/$userId');
      final list = (res.data['photos'] as List?) ?? [];
      if (list.isNotEmpty) {
        list.sort((a, b) => (a['id'] as int).compareTo(b['id'] as int));
        if (mounted) {
          setState(() => _mainPhotoUrl = '$BASE_URL${list.first['photo_url']}');
        }
      }
    } catch (_) {}
  }

  // Wrong main photo? Go back to upload screen and pick a new one.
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

  // 📸 Capture selfie from camera
  Future<void> captureSelfie() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.camera, // IMPORTANT: camera only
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

  // 🚀 Upload & verify
  Future<void> verifySelfie() async {
    if (_selfie == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please capture selfie first")),
      );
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
      setState(() {
        _loading = false;
        attemptsLeft = data["attempts_left"] as int?;
      });

      if (data["verified"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Profile Verified")),
        );
        if (onboarding) {
          _goHome();
        } else {
          Navigator.pop(context, true); // back to profile with success
        }
        return;
      }

      if (data["next_step"] == "manual_review") {
        setState(() => _underReview = true);
        return;
      }

      setState(() => _selfie = null); // force a fresh capture for the next try
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(data["message"] ?? "❌ Face not matched"),
          duration: const Duration(seconds: 6),
          action: onboarding
              ? SnackBarAction(label: "Change photo", onPressed: _changePhoto)
              : null,
        ),
      );
    } on DioException catch (e) {
      setState(() => _loading = false);
      final body = e.response?.data;
      final msg = body is Map
          ? (body["error"] ?? "Verification failed")
          : "Verification failed";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg.toString())),
      );
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Verification failed")),
      );
    }
  }

  Widget _reviewView() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.hourglass_top_rounded, size: 72, color: Colors.orange),
          const SizedBox(height: 20),
          const Text(
            "Your profile is under review",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          const Text(
            "We couldn't verify your selfie automatically. Our team will review it, usually within 24 hours. Your profile will become visible once approved.",
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          ElevatedButton(
            onPressed: _goHome,
            child: const Text("Continue to app"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_underReview) {
      return Scaffold(
        appBar: AppBar(title: Text("Selfie Verification")),
        body: _reviewView(),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text("Selfie Verification"),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            if (_mainPhotoUrl != null)
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(_mainPhotoUrl!,
                        width: 56, height: 56, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.broken_image, size: 40)),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      "Your selfie is matched with this main photo",
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                  if (onboarding)
                    TextButton(
                      onPressed: _changePhoto,
                      child: const Text("Change photo"),
                    ),
                ],
              ),

            SizedBox(height: 20),

            // 📸 Preview
            Container(
              width: double.infinity,
              height: 300,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(12),
              ),
              child: _selfie == null
                  ? Center(child: Text("No selfie captured"))
                  : ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  _selfie!,
                  fit: BoxFit.cover,
                ),
              ),
            ),

            SizedBox(height: 20),

            // 📸 Capture button
            ElevatedButton.icon(
              onPressed: captureSelfie,
              icon: Icon(Icons.camera_alt),
              label: Text("Capture Selfie"),
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50),
              ),
            ),

            SizedBox(height: 20),

            // 🚀 Verify button
            _loading
                ? CircularProgressIndicator()
                : ElevatedButton(
              onPressed: verifySelfie,
              child: Text("Verify Now"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                minimumSize: Size(double.infinity, 50),
              ),
            ),

            SizedBox(height: 20),

            // 💡 Instructions
            if (attemptsLeft != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  "Attempts left: $attemptsLeft of $maxAttempts",
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            Text(
              "Tips:\n• Look straight at camera\n• Good lighting\n• No sunglasses",
              style: TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}