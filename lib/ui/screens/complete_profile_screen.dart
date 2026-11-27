
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../services/api_service.dart';

import 'package:flutter/material.dart';
import '../../services/api_service.dart';

import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class CompleteProfileScreen extends StatefulWidget {
  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  String? gender;
  DateTime? dob;
  String? lookingFor;
  String? maritalStatus;

  // 🔄 Converted from Controllers to State Variables
  String? selectedCountry = "India"; // Default value
  String? selectedHeight;
  String? selectedWeight;
  bool countryLoaded = false;

  // 🌍 Country List Array
  final List<String> _countries = [
    "India", "United States", "United Kingdom", "Canada", "Australia",
    "Germany", "France", "United Arab Emirates", "Saudi Arabia", "Singapore",
    "Malaysia", "Nepal", "Bangladesh", "Sri Lanka", "Pakistan", "New Zealand"
    // Add any other countries you need here!
  ];

  // 📏 Generate Height List (e.g., 120 cm to 220 cm)
  List<String> _generateHeights() {
    return List.generate(101, (index) => "${120 + index} cm");
  }

  // ⚖️ Generate Weight List (30 kg to 200 kg)
  List<String> _generateWeights() {
    return List.generate(171, (index) => "${30 + index} kg");
  }

  Future<void> saveProfile(int userId) async {
    // Validation check ensuring everything is selected
    if (gender == null ||
        dob == null ||
        lookingFor == null ||
        maritalStatus == null ||
        selectedHeight == null ||
        selectedWeight == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please complete all mandatory choices")),
      );
      return;
    }

    // Extracting pure integers from strings like "175 cm" or "70 kg"
    final rawHeight = int.tryParse(selectedHeight!.replaceAll(RegExp(r'[^0-9]'), ''));
    final rawWeight = int.tryParse(selectedWeight!.replaceAll(RegExp(r'[^0-9]'), ''));

    try {
      await ApiService().put(
        '/api/users/$userId',
        data: {
          "gender": gender,
          "dob": dob.toString().split(" ")[0],
          "country": selectedCountry,
          "looking_for": lookingFor,
          "marital_status": maritalStatus,
          "weight": rawWeight,
          "height": rawHeight,
          "profile_completed": true,
        },
      );

      if (!mounted) return;
      // Next onboarding step: profile photos, then selfie verification
      Navigator.pushReplacementNamed(
        context,
        '/upload',
        arguments: {'userId': userId, 'onboarding': true},
      );
    } on DioException catch (e) {
      final msg = e.response?.data is Map
          ? (e.response!.data['error'] ?? 'Error updating profile')
          : 'Error updating profile';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg.toString())),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error updating profile: $e")),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    loadUserCountry();
  }

  Future<void> loadUserCountry() async {

    try {

      final userId =
      ModalRoute.of(context)?.settings.arguments as int?;

      if (userId == null) return;

      final res = await ApiService()
          .get('/api/users/$userId');

      setState(() {
        selectedCountry =
            res.data["country"] ?? "India";
      });

    } catch (e) {

      print("Country load error: $e");

    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = ModalRoute.of(context)!.settings.arguments as int;

    if (!countryLoaded) {
      countryLoaded = true;

      Future.microtask(() async {

        final userId =
        ModalRoute.of(context)!.settings.arguments as int;

        try {

          final res = await ApiService()
              .get('/api/users/$userId');

          setState(() {
            selectedCountry =
                res.data["country"] ?? "India";
          });

        } catch (e) {
          print(e);
        }

      });
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFAF3E7),
      appBar: AppBar(
        title: const Text("Complete Profile"),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Gender Dropdown
            DropdownButtonFormField<String>(
              value: gender,
              decoration: const InputDecoration(labelText: "Gender"),
              hint: const Text("Select Gender"),
              items: ["Male", "Female", "Other"].map((val) {
                return DropdownMenuItem(value: val, child: Text(val));
              }).toList(),
              onChanged: (v) => setState(() => gender = v),
            ),
            const SizedBox(height: 16),

            // Looking For Dropdown
            DropdownButtonFormField<String>(
              value: lookingFor,
              decoration: const InputDecoration(labelText: "Looking For"),
              hint: const Text("Looking For"),
              items: ["Relationship", "Friendship", "Marriage"].map((val) {
                return DropdownMenuItem(value: val, child: Text(val));
              }).toList(),
              onChanged: (v) => setState(() => lookingFor = v),
            ),
            const SizedBox(height: 16),

            // Marital Status Dropdown
            DropdownButtonFormField<String>(
              value: maritalStatus,
              decoration: const InputDecoration(labelText: "Marital Status"),
              hint: const Text("Marital Status"),
              items: ["Single", "Separated", "Divorced", "Widowed"].map((val) {
                return DropdownMenuItem(value: val, child: Text(val));
              }).toList(),
              onChanged: (v) => setState(() => maritalStatus = v),
            ),
            const SizedBox(height: 16),

            // 🌍 Country Dropdown
            // DropdownButtonFormField<String>(
            //   value: selectedCountry,
            //   decoration: const InputDecoration(labelText: "Country"),
            //   hint: const Text("Select Country"),
            //   items: _countries.map((val) {
            //     return DropdownMenuItem(value: val, child: Text(val));
            //   }).toList(),
            //   onChanged: (v) => setState(() => selectedCountry = v),
            // ),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 18,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on,
                    color: Color(0xFF800020),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      selectedCountry ?? "India",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 📏 ⚖️ Height & Weight Side-by-Side Dropdowns
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedHeight,
                    decoration: const InputDecoration(labelText: "Height"),
                    hint: const Text("Height (cm)"),
                    items: _generateHeights().map((val) {
                      return DropdownMenuItem(value: val, child: Text(val));
                    }).toList(),
                    onChanged: (v) => setState(() => selectedHeight = v),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedWeight,
                    decoration: const InputDecoration(labelText: "Weight"),
                    hint: const Text("Weight (kg)"),
                    items: _generateWeights().map((val) {
                      return DropdownMenuItem(value: val, child: Text(val));
                    }).toList(),
                    onChanged: (v) => setState(() => selectedWeight = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Date of Birth Button
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                backgroundColor: Colors.white,
                foregroundColor: Colors.black87,
                elevation: 1,
                side: BorderSide(color: Colors.grey.shade400, width: 1),
              ),
              icon: const Icon(Icons.calendar_today, color: Color(0xFF800020)),
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  firstDate: DateTime(1950),
                  // must be 18 or older
                  lastDate: DateTime(DateTime.now().year - 18,
                      DateTime.now().month, DateTime.now().day),
                  initialDate: DateTime(DateTime.now().year - 25,
                      DateTime.now().month, DateTime.now().day),
                );
                if (picked != null) {
                  setState(() => dob = picked);
                }
              },
              // label: Text(
              //   dob == null ? "Select DOB" : "DOB: ${dob.toString().split(" ")[0]}",
              //   style: const TextStyle(fontWeight: FontWeight.w500),
              // ),
              label: Text(
                dob == null
                    ? "Select DOB"
                    : "DOB: "
                    "${dob!.day.toString().padLeft(2, '0')}/"
                    "${dob!.month.toString().padLeft(2, '0')}/"
                    "${dob!.year}",
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Submit Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                backgroundColor: const Color(0xFF800020),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => saveProfile(userId),
              child: const Text("Continue", style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}

// class CompleteProfileScreen extends StatefulWidget {
//
//   @override
//   State<CompleteProfileScreen> createState() =>
//       _CompleteProfileScreenState();
// }
//
// class _CompleteProfileScreenState
//     extends State<CompleteProfileScreen> {
//
//   String? gender;
//
//   DateTime? dob;
//
//   Future<void> saveProfile(int userId) async {
//
//     await ApiService().put(
//       '/api/users/$userId',
//       data: {
//
//         "gender": gender,
//         "dob": dob.toString().split(" ")[0],
//       },
//     );
//
//     Navigator.pushReplacementNamed(
//       context,
//       '/feed',
//       arguments: userId,
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//
//     final userId =
//     ModalRoute.of(context)!.settings.arguments as int;
//
//     return Scaffold(
//
//       appBar: AppBar(
//         title: Text("Complete Profile"),
//       ),
//
//       body: Padding(
//         padding: EdgeInsets.all(20),
//
//         child: Column(
//
//           children: [
//
//             DropdownButtonFormField<String>(
//
//               value: gender,
//
//               hint: Text("Select Gender"),
//
//               items: [
//
//                 DropdownMenuItem(
//                   value: "Male",
//                   child: Text("Male"),
//                 ),
//
//                 DropdownMenuItem(
//                   value: "Female",
//                   child: Text("Female"),
//                 ),
//
//                 DropdownMenuItem(
//                   value: "Other",
//                   child: Text("Other"),
//                 ),
//               ],
//
//               onChanged: (v) {
//                 setState(() {
//                   gender = v;
//                 });
//               },
//             ),
//
//             SizedBox(height: 20),
//
//             ElevatedButton(
//
//               onPressed: () async {
//
//                 final picked =
//                 await showDatePicker(
//                   context: context,
//                   firstDate: DateTime(1970),
//                   lastDate: DateTime.now(),
//                   initialDate: DateTime(2000),
//                 );
//
//                 if (picked != null) {
//
//                   setState(() {
//                     dob = picked;
//                   });
//                 }
//               },
//
//               child: Text(
//                 dob == null
//                     ? "Select DOB"
//                     : dob.toString().split(" ")[0],
//               ),
//             ),
//
//             SizedBox(height: 30),
//
//             ElevatedButton(
//
//               onPressed: () {
//
//                 saveProfile(userId);
//               },
//
//               child: Text("Continue"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }