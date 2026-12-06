import 'user_photo.dart';

// class User {
//   final int id;
//   final String fullname;
//   final String email;
//   final String gender;
//   final String dob;
//   final List<UserPhoto> photos;
//
//   User({
//     required this.id,
//     required this.fullname,
//     required this.email,
//     required this.gender,
//     required this.dob,
//     required this.photos,
//   });
//
//   factory User.fromJson(Map<String, dynamic> j) {
//     final List photosJson = j['user_photos'] ?? j['photos'] ?? [];
//     return User(
//       id: j['id'] is int ? j['id'] : int.parse(j['id'].toString()),
//       fullname: j['fullname'] ?? '',
//       email: j['email'] ?? '',
//       gender: j['gender'] ?? '',
//       dob: j['dob'] ?? '',
//       photos: photosJson.map((p) => UserPhoto.fromJson(p)).cast<UserPhoto>().toList(),
//     );
//   }
// }
import 'user_photo.dart';

class User {
  final int id;
  final String fullname;
  final String email;
  final String gender;
  final String dob;

  // New Fields
  final String? about;
  final String? hobbies;
  final String? jobTitle;
  final String? education;
  final int? weight;
  final int? height;
  final String? interests;
  final String? relationshipGoal;
  final String? smoking;

  final String? drinking;

  // ➕ NEW FIELDS DEFINED HERE
  final String? country;
  final String? lookingFor;
  final String? maritalStatus;

  final bool isOnline;
  final String? lastSeen;
  final bool isVerified;

  final List<UserPhoto> photos;

  User({
    required this.id,
    required this.fullname,
    required this.email,
    required this.gender,
    required this.dob,
    required this.photos,
    required this.isOnline,
    this.lastSeen,
    required this.isVerified,
    this.about,
    this.hobbies,
    this.jobTitle,
    this.education,
    this.weight,
    this.height,
    this.interests,
    this.relationshipGoal,
    this.smoking,
    this.drinking,
    this.country,
    this.lookingFor,
    this.maritalStatus,
  });

  User copyWith({
    bool? isOnline,
    String? lastSeen,
  }) {
    return User(
      id: id,
      fullname: fullname,
      email: email,
      gender: gender,
      dob: dob,
      photos: photos,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      isVerified: isVerified,
      about: about,
      hobbies: hobbies,
      jobTitle: jobTitle,
      education: education,
      weight: weight,
      height: height,
      interests: interests,
      relationshipGoal: relationshipGoal,
      smoking: smoking,
      drinking: drinking,
      country: country,
      lookingFor: lookingFor,
      maritalStatus: maritalStatus,
    );
  }

  factory User.fromJson(Map<String, dynamic> j) {
    final List photosJson = j['user_photos'] ?? j['photos'] ?? [];
    print("Raw JSON user country payload value: ${j['country']}");
    return User(
      id: j['id'] == null
          ? 0
          : (j['id'] is int
          ? j['id']
          : int.tryParse(j['id'].toString()) ?? 0),

      fullname: j['fullname'] ?? '',
      email: j['email'] ?? '',
      gender: j['gender'] ?? '',
      dob: j['dob'] ?? '',

      about: j['about'],
      hobbies: j['hobbies'],
      jobTitle: j['job_title'],
      education: j['education'],
      weight: j['weight'],
      height: j['height'],
      interests: j['interests'],
      relationshipGoal: j['relationship_goal'],
      smoking: j['smoking'],
      drinking: j['drinking'],
      isVerified: j['is_verified'] == true ||
          j['is_verified'] == 1,

      // ➕ PARSE NEW FIELDS FROM DATABASE JSON
      country: j['country'] != null ? j['country'].toString() : 'India',
      lookingFor: j['looking_for'],
      maritalStatus: j['marital_status'],

      // ✅ ADD THESE
      // isOnline: int.tryParse(
      //   j['is_online'].toString(),
      // ) ==
      //     1,
      isOnline: j['is_online'].toString() == '1' ||
          j['is_online'] == true,

      lastSeen: j['last_seen'],

      photos: photosJson
          .map((p) => UserPhoto.fromJson(p))
          .toList(),
    );
  }

  // factory User.fromJson(Map<String, dynamic> j) {
  //   final List photosJson = j['user_photos'] ?? j['photos'] ?? [];
  //
  //   int parsedId = 0;
  //
  //   if (j['id'] != null) {
  //     parsedId = j['id'] is int
  //         ? j['id']
  //         : int.tryParse(j['id'].toString()) ?? 0;
  //   }
  //
  //   return User(
  //     id: parsedId,
  //     fullname: j['fullname'] ?? '',
  //     email: j['email'] ?? '',
  //     gender: j['gender'] ?? '',
  //     dob: j['dob'] ?? '',
  //
  //     about: j['about'],
  //     hobbies: j['hobbies'],
  //     jobTitle: j['job_title'],
  //     education: j['education'],
  //     weight: j['weight'],
  //     height: j['height'],
  //     interests: j['interests'],
  //     relationshipGoal: j['relationship_goal'],
  //     smoking: j['smoking'],
  //     drinking: j['drinking'],
  //
  //     photos: photosJson
  //         .map((p) => UserPhoto.fromJson(p))
  //         .toList(),
  //   );
  // }
  // factory User.fromJson(Map<String, dynamic> j) {
  //   final List photosJson = j['user_photos'] ?? j['photos'] ?? [];
  //
  //   return User(
  //     id: j['id'] is int ? j['id'] : int.parse(j['id'].toString()),
  //     fullname: j['fullname'] ?? '',
  //     email: j['email'] ?? '',
  //     gender: j['gender'] ?? '',
  //     dob: j['dob'] ?? '',
  //
  //     about: j['about'],
  //     hobbies: j['hobbies'],
  //     jobTitle: j['job_title'],
  //     education: j['education'],
  //     weight: j['weight'],
  //     height: j['height'],
  //     interests: j['interests'],
  //     relationshipGoal: j['relationship_goal'],
  //     smoking: j['smoking'],
  //     drinking: j['drinking'],
  //
  //     photos: photosJson.map((p) => UserPhoto.fromJson(p)).cast<UserPhoto>().toList(),
  //   );
  // }
}
