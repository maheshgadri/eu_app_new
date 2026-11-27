// class UserPhoto {
//   final String photoUrl;
//   UserPhoto({required this.photoUrl});
//   factory UserPhoto.fromJson(Map<String, dynamic> j) => UserPhoto(photoUrl: j['photo_url'] ?? j['photoUrl'] ?? '');
// }


// class UserPhoto {
//   final int id;
//   final String photoUrl;
//
//   UserPhoto({
//     required this.id,
//     required this.photoUrl,
//   });
//
//   factory UserPhoto.fromJson(Map<String, dynamic> json) {
//     return UserPhoto(
//       id: json['id'],
//       photoUrl: json['photo_url'],
//     );
//   }
// }

class UserPhoto {
  final int id;
  final String photoUrl;

  UserPhoto({
    required this.id,
    required this.photoUrl,
  });

  factory UserPhoto.fromJson(Map<String, dynamic> json) {
    return UserPhoto(
      id: json['id'] ?? 0,
      photoUrl: json['photo_url'] ?? json['photoUrl'] ?? "",
    );
  }
}