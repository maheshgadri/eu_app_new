import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../blocs/photo/photo_bloc.dart';
import '../../blocs/photo/photo_event.dart';
import '../../blocs/photo/photo_state.dart';
import '../../services/connectivity_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_states.dart';
import '../widgets/onboarding_progress.dart';

class UploadPhotosScreen extends StatefulWidget {
  const UploadPhotosScreen({super.key});

  @override
  State<UploadPhotosScreen> createState() => _UploadPhotosScreenState();
}

class _UploadPhotosScreenState extends State<UploadPhotosScreen> {
  final ImagePicker _picker = ImagePicker();
  final List<File> _images = [];

  int? userId;
  bool onboarding = false;
  bool _argsLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_argsLoaded) return;
    _argsLoaded = true;
    _resolveArgs();
  }

  Future<void> _resolveArgs() async {
    final arg = ModalRoute.of(context)?.settings.arguments;

    if (arg is Map) {
      userId = arg['userId'] as int?;
      onboarding = arg['onboarding'] == true;
    } else if (arg is int) {
      userId = arg;
    } else {
      final prefs = await SharedPreferences.getInstance();
      userId = prefs.getInt('userId') ?? 1;
    }
  }

  Future<void> pickImages() async {
    final List<XFile> picked = await _picker.pickMultiImage(
      imageQuality: 75,
    );

    if (picked.isNotEmpty) {
      setState(() {
        for (final x in picked) {
          if (_images.length < 3) {
            _images.add(File(x.path));
          }
        }
      });
    }
  }

  void removeImage(int index) {
    setState(() {
      _images.removeAt(index);
    });
  }

  Future<void> upload() async {
    if (_images.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select at least 1 photo")),
      );
      return;
    }

    final connected = await ConnectivityService().checkConnection();
    if (!connected) {
      if (mounted) showOfflineSnackBar(context);
      return;
    }

    if (userId == null) {
      final prefs = await SharedPreferences.getInstance();
      userId = prefs.getInt('userId') ?? 1;
    }

    if (!mounted) return;
    BlocProvider.of<PhotoBloc>(context).add(
      UploadPhotosRequested(userId!, _images, replace: onboarding),
    );
  }

  Widget _photoSlot(int index) {
    final hasFile = index < _images.length;
    final isMain = index == 0;

    return GestureDetector(
      onTap: hasFile ? null : pickImages,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: hasFile
                ? (isMain ? AppColors.accent : AppColors.border)
                : AppColors.border,
            width: hasFile && isMain ? 2 : 1.2,
          ),
        ),
        child: hasFile
            ? Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.file(_images[index], fit: BoxFit.cover),
                  ),
                  if (isMain)
                    Positioned(
                      left: 8,
                      bottom: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          "MAIN",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: GestureDetector(
                      onTap: () => removeImage(index),
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                          color: Colors.black87,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: AppColors.creamDeep,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add_photo_alternate_outlined,
                      color: AppColors.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isMain ? "Main Photo" : "Photo ${index + 1}",
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: const Text("Your Photos"),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: BlocConsumer<PhotoBloc, PhotoState>(
            listener: (ctx, state) {
              if (state is PhotoUploaded) {
                if (onboarding) {
                  Navigator.pushReplacementNamed(
                    context,
                    '/selfie-verification',
                    arguments: {'userId': userId, 'onboarding': true},
                  );
                } else {
                  Navigator.pushReplacementNamed(
                    context,
                    '/feed',
                    arguments: userId,
                  );
                }
              } else if (state is PhotoFailure) {
                if (ConnectivityService.isNetworkError(state.error)) {
                  showOfflineSnackBar(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.error)),
                  );
                }
              }
            },
            builder: (ctx, state) {
              final loading = state is PhotoLoading;
              return ElevatedButton(
                onPressed: loading ? null : upload,
                child: loading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _images.isEmpty
                            ? "Upload Photos"
                            : "Continue (${_images.length}/3)",
                      ),
              );
            },
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            if (onboarding) ...[
              const OnboardingProgress(
                step: 2,
                title: "Add your best photos",
                subtitle:
                    "Your Main Photo is compared with your live selfie for verification.",
              ),
              const SizedBox(height: 18),
            ],
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 3,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.78,
              ),
              itemBuilder: (_, index) => _photoSlot(index),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _images.length >= 3 ? null : pickImages,
              icon: const Icon(Icons.add_a_photo_outlined),
              label: Text(
                _images.length >= 3 ? "Maximum 3 photos added" : "Choose Photos",
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// class UploadPhotosScreen extends StatefulWidget {
//   @override State<UploadPhotosScreen> createState() => _UploadPhotosScreenState();
// }
//
// class _UploadPhotosScreenState extends State<UploadPhotosScreen> {
//   final ImagePicker _picker = ImagePicker();
//   List<File> _images = [];
//   // int userId = 1;
//   int? userId;
//   @override
//   // void didChangeDependencies() {
//   //   super.didChangeDependencies();
//   //   userId = ModalRoute.of(context)!.settings.arguments as int? ?? 1;
//   // }
//   @override
//   void didChangeDependencies() async {
//     super.didChangeDependencies();
//
//     final arg = ModalRoute.of(context)?.settings.arguments;
//
//     if (arg != null) {
//       userId = arg as int;
//     } else {
//       final prefs = await SharedPreferences.getInstance();
//       userId = prefs.getInt('userId') ?? 1;
//     }
//   }
//
//   Future<void> pickImages() async {
//     final List<XFile>? picked = await _picker.pickMultiImage(imageQuality: 75);
//     if (picked != null) setState(() => _images = picked.map((e) => File(e.path)).toList());
//   }
//
//   void upload() {
//     if (_images.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Pick images first")));
//       return;
//     }
//     BlocProvider.of<PhotoBloc>(context).add(UploadPhotosRequested(userId!, _images));
//   }
//
//   @override Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Upload Photos")),
//       body: Padding(
//         padding: EdgeInsets.all(16),
//         child: Column(children: [
//           ElevatedButton(onPressed: pickImages, child: Text("Pick Images (max 3)")),
//           SizedBox(height: 10),
//           _images.isEmpty ? Text("No images") : Wrap(spacing: 8, children: _images.map((f)=>Image.file(f, width: 100, height: 100, fit: BoxFit.cover)).toList()),
//           SizedBox(height: 16),
//           BlocConsumer<PhotoBloc, PhotoState>(
//             listener: (ctx, state) {
//               if (state is PhotoUploaded) {
//                 Navigator.pushReplacementNamed(context, '/feed', arguments: userId);
//               } else if (state is PhotoFailure) {
//                 ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.error)));
//               }
//             },
//             builder: (ctx, state) {
//               if (state is PhotoLoading) return CircularProgressIndicator();
//               return ElevatedButton(onPressed: upload, child: Text("Upload"));
//             },
//           )
//         ]),
//       ),
//     );
//   }
// }
