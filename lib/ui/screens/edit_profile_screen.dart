import 'package:flutter/material.dart';

import '../../common/constants.dart';
import '../../models/user.dart';
import '../../services/api_service.dart';


import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../common/constants.dart';
import '../../services/api_service.dart';

import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../common/constants.dart';
import '../../services/api_service.dart';

class EditProfileScreen extends StatefulWidget {
  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late User user;
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nameController;

  // 🔄 State Variables for Dropdowns & DOB Calendar
  DateTime? selectedDob;
  String? selectedCountry;
  String? selectedHeight;
  String? selectedWeight;
  bool _initialized = false;

  // 🌍 Country Options Array
  final List<String> _countries = [
    "India", "United States", "United Kingdom", "Canada", "Australia",
    "Germany", "France", "United Arab Emirates", "Saudi Arabia", "Singapore",
    "Malaysia", "Nepal", "Bangladesh", "Sri Lanka", "Pakistan", "New Zealand"
  ];

  // 📏 Helper to build Heights (120 cm to 220 cm)
  List<String> _generateHeights() {
    return List.generate(101, (index) => "${120 + index} cm");
  }

  // ⚖️ Helper to build Weights (30 kg to 200 kg)
  List<String> _generateWeights() {
    return List.generate(171, (index) => "${30 + index} kg");
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_initialized) {
      user = ModalRoute.of(context)!.settings.arguments as User;

      nameController = TextEditingController(text: user.fullname);

      // ✅ Initialize the Date of Birth from the user's existing string data
      try {
        selectedDob = DateTime.parse(user.dob);
      } catch (_) {
        selectedDob = DateTime(2000, 1, 1); // safe fallback layout
      }

      // Assign initial dropdown states directly from current user properties
      selectedCountry = _countries.contains(user.country) ? user.country : "India";
      selectedHeight = user.height != null ? "${user.height} cm" : null;
      selectedWeight = user.weight != null ? "${user.weight} kg" : null;

      _initialized = true;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  // Dynamic Age Calculator for UI text updating
  int calculateAge(DateTime birthDate) {
    final today = DateTime.now();
    int age = today.year - birthDate.year;
    if (today.month < birthDate.month ||
        (today.month == birthDate.month && today.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  Future<void> saveProfile() async {
    if (!_formKey.currentState!.validate() || selectedHeight == null || selectedWeight == null || selectedDob == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all properties")),
      );
      return;
    }

    // Strip units to parse clean integers for your backend fields
    final rawHeight = int.tryParse(selectedHeight!.replaceAll(RegExp(r'[^0-9]'), ''));
    final rawWeight = int.tryParse(selectedWeight!.replaceAll(RegExp(r'[^0-9]'), ''));

    final body = {
      "fullname": nameController.text.trim(),
      "dob": selectedDob.toString().split(" ")[0], // ✅ Extracts clean 'YYYY-MM-DD'
      "country": selectedCountry,
      "height": rawHeight,
      "weight": rawWeight,
    };

    try {
      await ApiService().put(
        "/api/users/${user.id}",
        data: body,
      );

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to update profile: $e")),
      );
    }
  }

  Future<void> deletePhoto(int photoId) async {
    try {
      await ApiService().delete("/photos/$photoId");
      setState(() {
        user.photos.removeWhere((p) => p.id == photoId);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Photo deleted")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Delete failed")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF3E7),
      appBar: AppBar(
        title: const Text("Edit Profile"),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: saveProfile,
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ================= PHOTOS SECTION =================
              const Text(
                "Photos",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: user.photos.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemBuilder: (context, index) {
                  final photo = user.photos[index];
                  return Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          "$BASE_URL${photo.photoUrl}",
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 5,
                        right: 5,
                        child: GestureDetector(
                          onTap: () => deletePhoto(photo.id),
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.delete, color: Colors.white, size: 18),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 25),

              // ================= PROFILE DETAILS SECTION =================
              const Text(
                "Profile Details",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // Name Field
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Name",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (val) => val == null || val.isEmpty ? "Name cannot be empty" : null,
              ),
              const SizedBox(height: 16),

              // 🌍 Country Dropdown
              // DropdownButtonFormField<String>(
              //   value: selectedCountry,
              //   decoration: const InputDecoration(
              //     labelText: "Country",
              //     border: OutlineInputBorder(),
              //     prefixIcon: Icon(Icons.location_on),
              //   ),
              //   items: _countries.map((country) {
              //     return DropdownMenuItem(value: country, child: Text(country));
              //   }).toList(),
              //   onChanged: (v) => setState(() => selectedCountry = v),
              // ),

              // 🌍 Country (Read Only from DB)
              TextFormField(
                initialValue: user.country ?? "India",
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: "Country",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                ),
              ),
              const SizedBox(height: 16),

              // 📏 ⚖️ Height & Weight Dropdown Row Combination
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: selectedHeight,
                      decoration: const InputDecoration(
                        labelText: "Height",
                        border: OutlineInputBorder(),
                      ),
                      hint: const Text("Select"),
                      items: _generateHeights().map((h) {
                        return DropdownMenuItem(value: h, child: Text(h));
                      }).toList(),
                      onChanged: (v) => setState(() => selectedHeight = v),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: selectedWeight,
                      decoration: const InputDecoration(
                        labelText: "Weight",
                        border: OutlineInputBorder(),
                      ),
                      hint: const Text("Select"),
                      items: _generateWeights().map((w) {
                        return DropdownMenuItem(value: w, child: Text(w));
                      }).toList(),
                      onChanged: (v) => setState(() => selectedWeight = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ✅ INTERACTIVE DOB CALENDAR BUTTON ROW
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 6),
                child: Text(
                  "Date of Birth",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black54),
                ),
              ),
              InkWell(
                onTap: () async {
                  final pickedDate = await showDatePicker(
                    context: context,
                    initialDate: selectedDob ?? DateTime(2000, 1, 1),
                    firstDate: DateTime(1960),
                    lastDate: DateTime.now(),
                  );
                  if (pickedDate != null) {
                    setState(() {
                      selectedDob = pickedDate;
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(4),
                    color: Colors.white,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, color: Color(0xFF800020), size: 20),
                      const SizedBox(width: 12),
                      // Text(
                      //   selectedDob == null
                      //       ? "Select Date of Birth"
                      //       : "${selectedDob!.toString().split(" ")[0]}  •  (${calculateAge(selectedDob!)} Years Old)",
                      //   style: const TextStyle(fontSize: 16, color: Colors.black87, fontWeight: FontWeight.w500),
                      // ),
                      Text(
                        selectedDob == null
                            ? "Select Date of Birth"
                            : "${selectedDob!.day.toString().padLeft(2, '0')}/"
                            "${selectedDob!.month.toString().padLeft(2, '0')}/"
                            "${selectedDob!.year}"
                            "  •  (${calculateAge(selectedDob!)} Years Old)",
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black87,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF800020),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: saveProfile,
                  child: const Text(
                    "Save Changes",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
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
// class EditProfileScreen extends StatefulWidget {
//   @override
//   _EditProfileScreenState createState() => _EditProfileScreenState();
// }
//
// class _EditProfileScreenState extends State<EditProfileScreen> {
//   late User user;
//   final _formKey = GlobalKey<FormState>();
//
//   late TextEditingController nameController;
//   late TextEditingController emailController;
//   late TextEditingController ageController;
//
//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     user = ModalRoute.of(context)!.settings.arguments as User;
//
//     nameController = TextEditingController(text: user.fullname);
//     emailController = TextEditingController(text: user.email);
//     ageController = TextEditingController(
//       text: calculateAge(user.dob).toString(),
//     );
//
//
//   }
//
//
//   Future<void> saveProfile() async {
//     final body = {
//       "fullname": nameController.text,
//       "email": emailController.text,
//       "age": ageController.text,
//     };
//     // await ApiService().put(
//     //   "/api/user/update/${user.id}",
//     //   data: body,
//     // );
//
//     await ApiService().put(
//       "/api/users/${user.id}",
//       data: body,
//     );
//
//
//     Navigator.pop(context);  // Go back to ProfileScreen
//   }
//
//   int calculateAge(String dob) {
//     final birthDate = DateTime.parse(dob);
//     final today = DateTime.now();
//
//     int age = today.year - birthDate.year;
//
//     if (today.month < birthDate.month ||
//         (today.month == birthDate.month && today.day < birthDate.day)) {
//       age--;
//     }
//
//     return age;
//   }
//
//   Future<void> deletePhoto(int photoId) async {
//     try {
//       await ApiService().delete("/photos/$photoId");
//
//       setState(() {
//         user.photos.removeWhere((p) => p.id == photoId);
//       });
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Photo deleted")),
//       );
//
//     } catch (e) {
//       print(e);
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Delete failed")),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Edit Profile"),
//         actions: [
//           IconButton(
//             icon: Icon(Icons.save),
//             onPressed: saveProfile,
//           )
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(16),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//
//               // PHOTOS SECTION
//               Text(
//                 "Photos",
//                 style: TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//
//               SizedBox(height: 12),
//
//               GridView.builder(
//                 shrinkWrap: true,
//                 physics: NeverScrollableScrollPhysics(),
//                 itemCount: user.photos.length,
//                 gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                   crossAxisCount: 3,
//                   crossAxisSpacing: 8,
//                   mainAxisSpacing: 8,
//                 ),
//                 itemBuilder: (context, index) {
//                   final photo = user.photos[index];
//
//                   return Stack(
//                     children: [
//
//                       // PHOTO
//                       ClipRRect(
//                         borderRadius: BorderRadius.circular(12),
//                         child: Image.network(
//                           "${BASE_URL}${photo.photoUrl}",
//                           width: double.infinity,
//                           height: double.infinity,
//                           fit: BoxFit.cover,
//                         ),
//                       ),
//
//                       // DELETE BUTTON
//                       Positioned(
//                         top: 5,
//                         right: 5,
//                         child: GestureDetector(
//                           onTap: () => deletePhoto(photo.id),
//
//                           child: Container(
//                             padding: EdgeInsets.all(5),
//                             decoration: BoxDecoration(
//                               color: Colors.red,
//                               shape: BoxShape.circle,
//                             ),
//                             child: Icon(
//                               Icons.delete,
//                               color: Colors.white,
//                               size: 18,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   );
//                 },
//               ),
//
//               SizedBox(height: 25),
//
//               // PROFILE SECTION
//               Text(
//                 "Profile Details",
//                 style: TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//
//               SizedBox(height: 16),
//
//               TextFormField(
//                 controller: nameController,
//                 decoration: InputDecoration(
//                   labelText: "Name",
//                   border: OutlineInputBorder(),
//                 ),
//               ),
//
//               SizedBox(height: 16),
//
//               TextFormField(
//                 controller: emailController,
//                 decoration: InputDecoration(
//                   labelText: "Email",
//                   border: OutlineInputBorder(),
//                 ),
//               ),
//
//               SizedBox(height: 16),
//
//               TextFormField(
//                 controller: ageController,
//                 decoration: InputDecoration(
//                   labelText: "Age",
//                   border: OutlineInputBorder(),
//                 ),
//                 keyboardType: TextInputType.number,
//               ),
//
//               SizedBox(height: 30),
//
//               SizedBox(
//                 width: double.infinity,
//                 height: 50,
//                 child: ElevatedButton(
//                   onPressed: saveProfile,
//                   child: Text("Save Profile"),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//       // body: Padding(
//       //   padding: EdgeInsets.all(16),
//       //   child: Form(
//       //     key: _formKey,
//       //     child: Column(
//       //       children: [
//       //         TextFormField(
//       //           controller: nameController,
//       //           decoration: InputDecoration(labelText: "Name"),
//       //         ),
//       //         TextFormField(
//       //           controller: emailController,
//       //           decoration: InputDecoration(labelText: "Email"),
//       //         ),
//       //         TextFormField(
//       //           controller: ageController,
//       //           decoration: InputDecoration(labelText: "Age"),
//       //           keyboardType: TextInputType.number,
//       //         ),
//       //       ],
//       //     ),
//       //   ),
//       // ),
//     );
//   }
// }
