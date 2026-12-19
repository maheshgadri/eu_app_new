import '../theme/app_theme.dart';
import '../widgets/app_states.dart';
import '../../services/connectivity_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_event.dart';
import '../../blocs/auth/auth_state.dart';

//
// class SignupScreen extends StatefulWidget {
//   @override
//   State<SignupScreen> createState() => _SignupScreenState();
// }
//
// class _SignupScreenState extends State<SignupScreen> {
//   final fullname = TextEditingController();
//   final email = TextEditingController();
//   final phone = TextEditingController();
//   final password = TextEditingController();
//
//   String? genderValue;
//   final dobController = TextEditingController();
//
//   Future<void> _pickDob() async {
//     DateTime? pickedDate = await showDatePicker(
//       context: context,
//       firstDate: DateTime(1960),
//       lastDate: DateTime.now(),
//       initialDate: DateTime(2000),
//     );
//
//     if (pickedDate != null) {
//       dobController.text = pickedDate.toIso8601String().split("T").first;
//       setState(() {});
//     }
//   }
//
//   void _signup() {
//     if (genderValue == null || dobController.text.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Please select gender and DOB")),
//       );
//       return;
//     }
//
//     final body = {
//       'fullname': fullname.text,
//       'email': email.text,
//       'phone': phone.text,
//       'gender': genderValue,
//       'dob': dobController.text,
//       'password': password.text
//     };
//
//     BlocProvider.of<AuthBloc>(context).add(SignupRequested(body));
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Signup")),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(16),
//         child: Column(children: [
//           TextField(
//             controller: fullname,
//             decoration: InputDecoration(labelText: "Full name"),
//           ),
//           TextField(
//             controller: email,
//             decoration: InputDecoration(labelText: "Email"),
//           ),
//           TextField(
//             controller: phone,
//             decoration: InputDecoration(labelText: "Phone"),
//             keyboardType: TextInputType.phone,
//           ),
//
//           SizedBox(height: 10),
//
//           // ---------------------- GENDER DROPDOWN -------------------------
//           DropdownButtonFormField<String>(
//             decoration: InputDecoration(
//               labelText: "Gender",
//               border: OutlineInputBorder(),
//             ),
//             value: genderValue,
//             items: ["Male", "Female", "Other"]
//                 .map((g) => DropdownMenuItem(value: g, child: Text(g)))
//                 .toList(),
//             onChanged: (value) => setState(() => genderValue = value),
//           ),
//
//           SizedBox(height: 20),
//
//           // ------------------------- DOB PICKER --------------------------
//           TextField(
//             controller: dobController,
//             readOnly: true,
//             decoration: InputDecoration(
//               labelText: "DOB (YYYY-MM-DD)",
//               suffixIcon: Icon(Icons.calendar_month),
//               border: OutlineInputBorder(),
//             ),
//             onTap: _pickDob,
//           ),
//
//           SizedBox(height: 20),
//
//           TextField(
//             controller: password,
//             decoration: InputDecoration(labelText: "Password"),
//             obscureText: true,
//           ),
//
//           SizedBox(height: 20),
//
//           BlocConsumer<AuthBloc, AuthState>(
//             listener: (ctx, state) {
//               if (state is AuthSuccess) {
//                 final id = state.data['userId'];
//
//                 Navigator.pushReplacementNamed(
//                   context,
//                   '/upload',
//                   arguments: id ?? 1,
//                 );
//               } else if (state is AuthFailure) {
//                 ScaffoldMessenger.of(context)
//                     .showSnackBar(SnackBar(content: Text(state.message)));
//               }
//             },
//             builder: (ctx, state) {
//               if (state is AuthLoading)
//                 return CircularProgressIndicator();
//
//               return ElevatedButton(
//                 onPressed: _signup,
//                 child: Text("Signup"),
//               );
//             },
//           ),
//         ]),
//       ),
//     );
//   }
// }

class SignupScreen extends StatefulWidget {
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final fullname = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final password = TextEditingController();

  String? genderValue;
  final dobController = TextEditingController();

  Future<void> _pickDob() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      firstDate: DateTime(1960),
      lastDate: DateTime.now(),
      initialDate: DateTime(2000),
    );

    if (pickedDate != null) {
      dobController.text = pickedDate.toIso8601String().split("T").first;
      setState(() {});
    }
  }

  Future<void> _signup() async {
    if (genderValue == null || dobController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select gender and DOB")),
      );
      return;
    }

    final online = await ConnectivityService().checkConnection();
    if (!mounted) return;
    if (!online) {
      showOfflineSnackBar(context);
      return;
    }

    final body = {
      'fullname': fullname.text,
      'email': email.text,
      'phone': phone.text,
      'gender': genderValue,
      'dob': dobController.text,
      'password': password.text
    };

    BlocProvider.of<AuthBloc>(context).add(SignupRequested(body));
  }

  @override
  // Widget build(BuildContext context) {
  //   return Scaffold(
  //     body: Stack(
  //       children: [
  //         // Gradient background
  //         Container(
  //           decoration: BoxDecoration(
  //             gradient: LinearGradient(
  //               colors: [Colors.pinkAccent, Colors.deepPurpleAccent],
  //               begin: Alignment.topLeft,
  //               end: Alignment.bottomRight,
  //             ),
  //           ),
  //         ),
  //         Container(color: Colors.black.withOpacity(0.2)), // overlay
  //         SafeArea(
  //           child: Center(
  //             child: SingleChildScrollView(
  //               padding: EdgeInsets.symmetric(horizontal: 32),
  //               child: Column(
  //                 children: [
  //                   Text(
  //                     "Create Account",
  //                     style: TextStyle(
  //                       color: Colors.white,
  //                       fontSize: 32,
  //                       fontWeight: FontWeight.bold,
  //                     ),
  //                   ),
  //                   SizedBox(height: 10),
  //                   Text(
  //                     "Sign up to start swiping",
  //                     style: TextStyle(color: Colors.white70, fontSize: 16),
  //                   ),
  //                   SizedBox(height: 30),
  //
  //                   _buildInputField(controller: fullname, hintText: "Full Name", icon: Icons.person),
  //                   SizedBox(height: 16),
  //                   _buildInputField(controller: email, hintText: "Email", icon: Icons.email_outlined),
  //                   SizedBox(height: 16),
  //                   _buildInputField(controller: phone, hintText: "Phone", icon: Icons.phone, keyboardType: TextInputType.phone),
  //                   SizedBox(height: 16),
  //
  //                   // Gender dropdown
  //                   DropdownButtonFormField<String>(
  //                     decoration: InputDecoration(
  //                       filled: true,
  //                       fillColor: Colors.white.withOpacity(0.2),
  //                       prefixIcon: Icon(Icons.transgender, color: Colors.white70),
  //                       labelText: "Gender",
  //                       labelStyle: TextStyle(color: Colors.white70),
  //                       border: OutlineInputBorder(
  //                         borderRadius: BorderRadius.circular(30),
  //                         borderSide: BorderSide.none,
  //                       ),
  //                     ),
  //                     dropdownColor: Colors.deepPurpleAccent,
  //                     value: genderValue,
  //                     items: ["Male", "Female", "Other"]
  //                         .map((g) => DropdownMenuItem(value: g, child: Text(g, style: TextStyle(color: Colors.white))))
  //                         .toList(),
  //                     onChanged: (value) => setState(() => genderValue = value),
  //                   ),
  //                   SizedBox(height: 16),
  //
  //                   // DOB picker
  //                   TextField(
  //                     controller: dobController,
  //                     readOnly: true,
  //                     style: TextStyle(color: Colors.white),
  //                     decoration: InputDecoration(
  //                       filled: true,
  //                       fillColor: Colors.white.withOpacity(0.2),
  //                       labelText: "DOB (YYYY-MM-DD)",
  //                       labelStyle: TextStyle(color: Colors.white70),
  //                       prefixIcon: Icon(Icons.calendar_month, color: Colors.white70),
  //                       border: OutlineInputBorder(
  //                         borderRadius: BorderRadius.circular(30),
  //                         borderSide: BorderSide.none,
  //                       ),
  //                     ),
  //                     onTap: _pickDob,
  //                   ),
  //                   SizedBox(height: 16),
  //
  //                   _buildInputField(controller: password, hintText: "Password", icon: Icons.lock_outline, obscureText: true),
  //                   SizedBox(height: 30),
  //
  //                   BlocConsumer<AuthBloc, AuthState>(
  //                     listener: (ctx, state) {
  //                       if (state is AuthSuccess) {
  //                         final id = state.data['userId'];
  //                         Navigator.pushReplacementNamed(context, '/upload', arguments: id ?? 1);
  //                       } else if (state is AuthFailure) {
  //                         ScaffoldMessenger.of(context)
  //                             .showSnackBar(SnackBar(content: Text(state.message)));
  //                       }
  //                     },
  //                     builder: (ctx, state) {
  //                       if (state is AuthLoading) return CircularProgressIndicator(color: Colors.white);
  //                       return ElevatedButton(
  //                         onPressed: _signup,
  //                         style: ElevatedButton.styleFrom(
  //                           backgroundColor: Colors.white,
  //                           foregroundColor: Colors.pinkAccent,
  //                           minimumSize: Size(double.infinity, 55),
  //                           shape: RoundedRectangleBorder(
  //                             borderRadius: BorderRadius.circular(30),
  //                           ),
  //                         ),
  //                         child: Text("Sign Up", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
  //                       );
  //                     },
  //                   ),
  //
  //                   SizedBox(height: 20),
  //
  //                   Row(
  //                     mainAxisAlignment: MainAxisAlignment.center,
  //                     children: [
  //                       Text("Already have an account?", style: TextStyle(color: Colors.white70)),
  //                       TextButton(
  //                         onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
  //                         child: Text("Login", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
  //                       )
  //                     ],
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.gradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withOpacity(0.25),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.accent, width: 1.5),
                    ),
                    child: const Icon(Icons.favorite,
                        color: AppColors.accent, size: 40),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    "Create Account",
                    style: TextStyle(
                      color: AppColors.background,
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      fontFamilyFallback: AppColors.serif,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Join and start swiping",
                    style: TextStyle(
                      color: AppColors.creamDeep,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 24),

                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.18),
                          blurRadius: 30,
                          offset: const Offset(0, 14),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildInputField(
                          controller: fullname,
                          hintText: "Full Name",
                          icon: Icons.person_outline,
                        ),
                        const SizedBox(height: 14),
                        _buildInputField(
                          controller: email,
                          hintText: "Email",
                          icon: Icons.email_outlined,
                        ),
                        const SizedBox(height: 14),
                        _buildInputField(
                          controller: phone,
                          hintText: "Phone",
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 14),

                        // Gender
                        DropdownButtonFormField<String>(
                          initialValue: genderValue,
                          borderRadius: BorderRadius.circular(16),
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.transgender),
                          ),
                          hint: const Text("Gender",
                              style: TextStyle(color: AppColors.textMuted)),
                          items: ["Male", "Female", "Transgender"]
                              .map((g) => DropdownMenuItem(
                                    value: g,
                                    child: Text(g),
                                  ))
                              .toList(),
                          onChanged: (value) =>
                              setState(() => genderValue = value),
                        ),

                        const SizedBox(height: 14),

                        _buildInputField(
                          controller: dobController,
                          hintText: "Date of Birth",
                          icon: Icons.calendar_month_outlined,
                          readOnly: true,
                          onTap: _pickDob,
                        ),
                        const SizedBox(height: 14),
                        _buildInputField(
                          controller: password,
                          hintText: "Password",
                          icon: Icons.lock_outline,
                          obscureText: true,
                        ),
                        const SizedBox(height: 24),

                        BlocConsumer<AuthBloc, AuthState>(
                          listener: (ctx, state) {
                            if (state is AuthSuccess) {
                              if (state.isSignup) {
                                Navigator.pushReplacementNamed(
                                  context,
                                  '/upload',
                                  arguments: state.data['userId'] ?? 1,
                                );
                              }
                            } else if (state is AuthFailure) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(state.message)),
                              );
                            }
                          },
                          builder: (ctx, state) {
                            if (state is AuthLoading) {
                              return const SizedBox(
                                height: 54,
                                child: Center(
                                  child: CircularProgressIndicator(
                                      color: AppColors.primary),
                                ),
                              );
                            }

                            return ElevatedButton(
                              onPressed: _signup,
                              child: const Text("Sign Up"),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Already have an account?",
                        style: TextStyle(color: Colors.white70),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pushReplacementNamed(
                          context,
                          '/login',
                        ),
                        style: TextButton.styleFrom(
                            foregroundColor: Colors.white),
                        child: const Text(
                          "Login",
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            decoration: TextDecoration.underline,
                            decorationColor: Colors.white,
                          ),
                        ),
                      )
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool obscureText = false,
    TextInputType? keyboardType,
    VoidCallback? onTap,
    bool readOnly = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      onTap: onTap,
      readOnly: readOnly,
      style: const TextStyle(color: AppColors.textDark),
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: Icon(icon),
      ),
    );
  }
  // Widget _buildInputField({
  //   required TextEditingController controller,
  //   required String hintText,
  //   required IconData icon,
  //   bool obscureText = false,
  //   TextInputType? keyboardType,
  // }) {
  //   return
  //     TextField(
  //     controller: controller,
  //     obscureText: obscureText,
  //     keyboardType: keyboardType,
  //     style: TextStyle(color: Colors.white),
  //     decoration: InputDecoration(
  //       filled: true,
  //       fillColor: Colors.white.withOpacity(0.2),
  //       hintText: hintText,
  //       hintStyle: TextStyle(color: Colors.white70),
  //       prefixIcon: Icon(icon, color: Colors.white70),
  //       border: OutlineInputBorder(
  //         borderRadius: BorderRadius.circular(30),
  //         borderSide: BorderSide.none,
  //       ),
  //     ),
  //   );
  // }
}


