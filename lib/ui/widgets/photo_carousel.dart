import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../common/constants.dart';
import '../screens/full_screen_gallery.dart';

// class PhotoCarousel extends StatelessWidget {
//   final List<String> photos;
//   const PhotoCarousel({super.key, required this.photos});
//
//   String fixUrl(String url) {
//     if (url.startsWith("http")) return url;
//     return "http://10.0.2.2:5001$url";
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (photos.isEmpty) {
//       return Container(
//         height: 200,
//         color: Colors.grey.shade200,
//         child: const Center(child: Icon(Icons.person, size: 48)),
//       );
//     }
//
//     return SizedBox(
//       height: 250,
//       child: PageView.builder(
//         itemCount: photos.length,
//         scrollDirection: Axis.horizontal,
//         itemBuilder: (context, index) {
//           return CachedNetworkImage(
//             imageUrl: fixUrl(photos[index]),
//             fit: BoxFit.cover,
//             width: double.infinity,
//           );
//         },
//       ),
//     );
//   }
// }



class PhotoCarousel extends StatelessWidget {
  final List<String> photos;
  const PhotoCarousel({super.key, required this.photos});

  String fixUrl(String url) {
    if (url.startsWith("http")) return url;
    return "$BASE_URL$url";
  }

  @override
  Widget build(BuildContext context) {
    // 📏 Dynamically calculates 45% of the actual device screen height
    final double dynamicHeight = MediaQuery.of(context).size.height * 0.45;

    if (photos.isEmpty) {
      return Container(
        height: dynamicHeight,
        color: Colors.grey.shade200,
        child: const Center(child: Icon(Icons.person, size: 64)),
      );
    }

    int displayCount = photos.length > 4 ? 4 : photos.length;

    return SizedBox(
      height: dynamicHeight,
      child: Row(
        children: List.generate(displayCount, (index) {
          bool isLast = index == 3 && photos.length > 4;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FullScreenGallery(photos: photos, initialIndex: index,),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: CachedNetworkImage(
                        imageUrl: fixUrl(photos[index]),
                        fit: BoxFit.cover,
                      ),
                    ),

                    // 🔥 "+X" OVERLAY
                    if (isLast)
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            "+${photos.length - 3}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
