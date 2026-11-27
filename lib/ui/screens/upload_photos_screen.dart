import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../blocs/photo/photo_bloc.dart';
import '../../blocs/photo/photo_event.dart';
import '../../blocs/photo/photo_state.dart';
import 'dart:io';


import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';



class UploadPhotosScreen extends StatefulWidget {
  @override
  State<UploadPhotosScreen> createState() => _UploadPhotosScreenState();
}

class _UploadPhotosScreenState extends State<UploadPhotosScreen> {
  final ImagePicker _picker = ImagePicker();

  List<File> _images = [];

  int? userId;
  bool onboarding = false; // true when coming from the Google sign-in flow

  @override
  void didChangeDependencies() async {
    super.didChangeDependencies();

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
    final List<XFile>? picked = await _picker.pickMultiImage(
      imageQuality: 75,
    );

    if (picked != null) {
      setState(() {
        _images = picked
            .take(3)
            .map((e) => File(e.path))
            .toList();
      });
    }
  }

  void removeImage(int index) {
    setState(() {
      _images.removeAt(index);
    });
  }

  void upload() {
    if (_images.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select photos first"),
        ),
      );
      return;
    }

    BlocProvider.of<PhotoBloc>(context).add(
      UploadPhotosRequested(userId!, _images, replace: onboarding),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF3E7),

      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: const Text(
          "Upload Photos",
          style: TextStyle(
            color: Color(0xFF800020),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// HEADER
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    )
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1E4CF),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.photo_library_rounded,
                        size: 42,
                        color: Color(0xFF800020),
                      ),
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      "Add Your Best Photos",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF800020),
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      "Upload up to 3 photos to complete your profile and get more matches.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF800020),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: pickImages,
                        icon: const Icon(Icons.add_a_photo, color: Colors.white),
                        label: const Text(
                          "Choose Photos",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                "Selected Photos",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF800020),
                ),
              ),

              const SizedBox(height: 14),

              Expanded(
                child: _images.isEmpty
                    ? Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Color(0xFFF1E4CF),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.image_not_supported_outlined,
                        size: 60,
                        color: Colors.grey.shade400,
                      ),

                      const SizedBox(height: 12),

                      Text(
                        "No photos selected",
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                )
                    : GridView.builder(
                  itemCount: _images.length,
                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  itemBuilder: (context, index) {
                    return Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 8,
                                offset: Offset(0, 3),
                              )
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Image.file(
                              _images[index],
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),

                        Positioned(
                          top: 8,
                          right: 8,
                          child: GestureDetector(
                            onTap: () => removeImage(index),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              BlocConsumer<PhotoBloc, PhotoState>(
                listener: (ctx, state) {
                  if (state is PhotoUploaded) {
                    if (onboarding) {
                      // Next onboarding step: selfie verification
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
                  }

                  else if (state is PhotoFailure) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(state.error)),
                    );
                  }
                },

                builder: (ctx, state) {

                  if (state is PhotoLoading) {
                    return Container(
                      width: double.infinity,
                      height: 55,
                      decoration: BoxDecoration(
                        color: const Color(0xFF800020),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: Colors.white,
                        ),
                      ),
                    );
                  }

                  return SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF800020),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: upload,
                      child: const Text(
                        "Upload Photos",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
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
