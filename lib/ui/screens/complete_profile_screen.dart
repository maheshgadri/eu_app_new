
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../services/connectivity_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_states.dart';
import '../widgets/onboarding_progress.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  String? gender;
  DateTime? dob;
  String? lookingFor;
  String? maritalStatus;

  String? selectedCountry = "India";
  String? selectedHeight;
  String? selectedWeight;
  bool countryLoaded = false;
  bool _saving = false;

  final List<String> _genderOptions = const ["Male", "Female", "Transgender"];
  final List<String> _lookingForOptions = const [
    "Relationship",
    "Friendship",
    "Marriage"
  ];
  final List<String> _maritalOptions = const [
    "Single",
    "Separated",
    "Divorced",
    "Widowed"
  ];

  List<String> _generateHeights() =>
      List.generate(101, (index) => "${120 + index} cm");

  List<String> _generateWeights() =>
      List.generate(171, (index) => "${30 + index} kg");

  Future<void> saveProfile(int userId) async {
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

    final connected = await ConnectivityService().checkConnection();
    if (!connected) {
      if (mounted) showOfflineSnackBar(context);
      return;
    }

    final rawHeight =
        int.tryParse(selectedHeight!.replaceAll(RegExp(r'[^0-9]'), ''));
    final rawWeight =
        int.tryParse(selectedWeight!.replaceAll(RegExp(r'[^0-9]'), ''));

    setState(() => _saving = true);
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
      Navigator.pushReplacementNamed(
        context,
        '/upload',
        arguments: {'userId': userId, 'onboarding': true},
      );
    } on DioException catch (e) {
      if (!mounted) return;
      if (ConnectivityService.isNetworkError(e)) {
        showOfflineSnackBar(context);
      } else {
        final msg = e.response?.data is Map
            ? (e.response!.data['error'] ?? 'Error updating profile')
            : 'Error updating profile';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg.toString())),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error updating profile: $e")),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _loadUserCountry(int userId) async {
    try {
      final res = await ApiService().get('/api/users/$userId');
      if (!mounted) return;
      setState(() {
        selectedCountry = res.data["country"] ?? "India";
      });
    } catch (_) {}
  }

  Widget _chipSection({
    required String title,
    required IconData icon,
    required List<String> options,
    required String? selected,
    required ValueChanged<String> onSelected,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: options.map((opt) {
              final active = selected == opt;
              return InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () => onSelected(opt),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: active ? AppColors.primary : AppColors.background,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: active ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Text(
                    opt,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: active ? Colors.white : AppColors.textDark,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = ModalRoute.of(context)!.settings.arguments as int;

    if (!countryLoaded) {
      countryLoaded = true;
      Future.microtask(() => _loadUserCountry(userId));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Complete Profile"),
        centerTitle: true,
        elevation: 0,
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: ElevatedButton(
            onPressed: _saving ? null : () => saveProfile(userId),
            child: _saving
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : const Text("Continue"),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const OnboardingProgress(
              step: 1,
              title: "Tell us about you",
              subtitle: "This helps us show relevant matches near you.",
            ),
            const SizedBox(height: 16),

            _chipSection(
              title: "I identify as",
              icon: Icons.person_outline,
              options: _genderOptions,
              selected: gender,
              onSelected: (v) => setState(() => gender = v),
            ),
            const SizedBox(height: 14),

            _chipSection(
              title: "Looking for",
              icon: Icons.favorite_border,
              options: _lookingForOptions,
              selected: lookingFor,
              onSelected: (v) => setState(() => lookingFor = v),
            ),
            const SizedBox(height: 14),

            _chipSection(
              title: "Marital status",
              icon: Icons.auto_awesome_outlined,
              options: _maritalOptions,
              selected: maritalStatus,
              onSelected: (v) => setState(() => maritalStatus = v),
            ),
            const SizedBox(height: 14),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      selectedCountry ?? "India",
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  const Text(
                    "Detected",
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: selectedHeight,
                    decoration: const InputDecoration(labelText: "Height"),
                    hint: const Text("Height"),
                    items: _generateHeights()
                        .map((val) =>
                            DropdownMenuItem(value: val, child: Text(val)))
                        .toList(),
                    onChanged: (v) => setState(() => selectedHeight = v),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: selectedWeight,
                    decoration: const InputDecoration(labelText: "Weight"),
                    hint: const Text("Weight"),
                    items: _generateWeights()
                        .map((val) =>
                            DropdownMenuItem(value: val, child: Text(val)))
                        .toList(),
                    onChanged: (v) => setState(() => selectedWeight = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  firstDate: DateTime(1950),
                  lastDate: DateTime(DateTime.now().year - 18,
                      DateTime.now().month, DateTime.now().day),
                  initialDate: DateTime(DateTime.now().year - 25,
                      DateTime.now().month, DateTime.now().day),
                );
                if (picked != null) {
                  setState(() => dob = picked);
                }
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        dob == null
                            ? "Select Date of Birth (18+)"
                            : "DOB: "
                                "${dob!.day.toString().padLeft(2, '0')}/"
                                "${dob!.month.toString().padLeft(2, '0')}/"
                                "${dob!.year}",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: dob == null
                              ? AppColors.textMuted
                              : AppColors.textDark,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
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