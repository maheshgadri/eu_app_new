import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../common/constants.dart';
import '../../models/user.dart';
import '../../services/api_service.dart';
import '../../services/connectivity_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_states.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late User user;
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController aboutController;
  late TextEditingController jobController;
  late TextEditingController educationController;
  late TextEditingController hobbiesController;
  late TextEditingController interestsController;
  late TextEditingController goalController;

  DateTime? selectedDob;
  String? selectedCountry;
  String? selectedHeight;
  String? selectedWeight;
  bool _initialized = false;
  bool _saving = false;

  final List<String> _countries = const [
    "India",
    "United States",
    "United Kingdom",
    "Canada",
    "Australia",
    "Germany",
    "France",
    "United Arab Emirates",
    "Saudi Arabia",
    "Singapore",
    "Malaysia",
    "Nepal",
    "Bangladesh",
    "Sri Lanka",
    "Pakistan",
    "New Zealand"
  ];

  List<String> _generateHeights() =>
      List.generate(101, (index) => "${120 + index} cm");

  List<String> _generateWeights() =>
      List.generate(171, (index) => "${30 + index} kg");

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_initialized) {
      user = ModalRoute.of(context)!.settings.arguments as User;

      nameController = TextEditingController(text: user.fullname);
      aboutController = TextEditingController(text: user.about ?? '');
      jobController = TextEditingController(text: user.jobTitle ?? '');
      educationController = TextEditingController(text: user.education ?? '');
      hobbiesController = TextEditingController(text: user.hobbies ?? '');
      interestsController = TextEditingController(text: user.interests ?? '');
      goalController =
          TextEditingController(text: user.relationshipGoal ?? '');

      try {
        selectedDob = DateTime.parse(user.dob);
      } catch (_) {
        selectedDob = DateTime(2000, 1, 1);
      }

      selectedCountry =
          _countries.contains(user.country) ? user.country : "India";
      selectedHeight = user.height != null ? "${user.height} cm" : null;
      selectedWeight = user.weight != null ? "${user.weight} kg" : null;

      _initialized = true;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    aboutController.dispose();
    jobController.dispose();
    educationController.dispose();
    hobbiesController.dispose();
    interestsController.dispose();
    goalController.dispose();
    super.dispose();
  }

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
    if (!_formKey.currentState!.validate() ||
        selectedHeight == null ||
        selectedWeight == null ||
        selectedDob == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all required fields")),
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

    final body = {
      "fullname": nameController.text.trim(),
      "dob": selectedDob.toString().split(" ")[0],
      "country": selectedCountry,
      "height": rawHeight,
      "weight": rawWeight,
      "about": aboutController.text.trim(),
      "job_title": jobController.text.trim(),
      "education": educationController.text.trim(),
      "hobbies": hobbiesController.text.trim(),
      "interests": interestsController.text.trim(),
      "relationship_goal": goalController.text.trim(),
    };

    setState(() => _saving = true);
    try {
      await ApiService().put("/api/users/${user.id}", data: body);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      if (ConnectivityService.isNetworkError(e)) {
        showOfflineSnackBar(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to update profile: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> deletePhoto(int photoId) async {
    final connected = await ConnectivityService().checkConnection();
    if (!connected) {
      if (mounted) showOfflineSnackBar(context);
      return;
    }
    try {
      await ApiService().delete("/photos/$photoId");
      if (!mounted) return;
      setState(() {
        user.photos.removeWhere((p) => p.id == photoId);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Photo deleted")),
      );
    } catch (e) {
      if (!mounted) return;
      if (ConnectivityService.isNetworkError(e)) {
        showOfflineSnackBar(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Delete failed")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Edit Profile"),
        actions: [
          TextButton(
            onPressed: _saving ? null : saveProfile,
            child: const Text("Save"),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: ElevatedButton(
            onPressed: _saving ? null : saveProfile,
            child: _saving
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : const Text("Save Changes"),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Photos",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        '/upload',
                        arguments: {'userId': user.id, 'onboarding': false},
                      );
                    },
                    icon: const Icon(Icons.add_a_photo_outlined, size: 16),
                    label: const Text("Add Photos"),
                  ),
                ],
              ),
              const SizedBox(height: 10),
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
                        borderRadius: BorderRadius.circular(14),
                        child: CachedNetworkImage(
                          imageUrl: resolvePhotoUrl(photo.photoUrl),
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
                              color: Colors.black87,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 15,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 22),

              const Text(
                "Basic Info",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Name",
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (val) =>
                    val == null || val.isEmpty ? "Name cannot be empty" : null,
              ),
              const SizedBox(height: 14),

              TextFormField(
                initialValue: user.country ?? "India",
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: "Country",
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: selectedHeight,
                      decoration: const InputDecoration(labelText: "Height"),
                      hint: const Text("Select"),
                      items: _generateHeights()
                          .map(
                              (h) => DropdownMenuItem(value: h, child: Text(h)))
                          .toList(),
                      onChanged: (v) => setState(() => selectedHeight = v),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: selectedWeight,
                      decoration: const InputDecoration(labelText: "Weight"),
                      hint: const Text("Select"),
                      items: _generateWeights()
                          .map(
                              (w) => DropdownMenuItem(value: w, child: Text(w)))
                          .toList(),
                      onChanged: (v) => setState(() => selectedWeight = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () async {
                  final pickedDate = await showDatePicker(
                    context: context,
                    initialDate: selectedDob ?? DateTime(2000, 1, 1),
                    firstDate: DateTime(1960),
                    lastDate: DateTime(DateTime.now().year - 18,
                        DateTime.now().month, DateTime.now().day),
                  );
                  if (pickedDate != null) {
                    setState(() => selectedDob = pickedDate);
                  }
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        color: AppColors.accent,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        selectedDob == null
                            ? "Select Date of Birth"
                            : "${selectedDob!.day.toString().padLeft(2, '0')}/"
                                "${selectedDob!.month.toString().padLeft(2, '0')}/"
                                "${selectedDob!.year}"
                                " • ${calculateAge(selectedDob!)} yrs",
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.textDark,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),
              const Text(
                "About & Story",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: aboutController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "About Me",
                  hintText: "Write something genuine about yourself...",
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: goalController,
                decoration: const InputDecoration(
                  labelText: "Relationship Goal",
                  hintText: "e.g., Long-term partner, meaningful connection",
                  prefixIcon: Icon(Icons.favorite_border),
                ),
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: jobController,
                decoration: const InputDecoration(
                  labelText: "Job Title",
                  prefixIcon: Icon(Icons.work_outline),
                ),
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: educationController,
                decoration: const InputDecoration(
                  labelText: "Education",
                  prefixIcon: Icon(Icons.school_outlined),
                ),
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: hobbiesController,
                decoration: const InputDecoration(
                  labelText: "Hobbies (comma separated)",
                  hintText: "Coffee, Travel, Reading",
                  prefixIcon: Icon(Icons.local_cafe_outlined),
                ),
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: interestsController,
                decoration: const InputDecoration(
                  labelText: "Interests (comma separated)",
                  hintText: "Music, Cinema, Fitness",
                  prefixIcon: Icon(Icons.interests_outlined),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
