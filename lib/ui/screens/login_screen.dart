import '../theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_event.dart';
import '../../blocs/auth/auth_state.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
// class LoginScreen extends StatefulWidget { @override State<LoginScreen> createState() => _LoginScreenState(); }
//
// class _LoginScreenState extends State<LoginScreen> {
//   final _email = TextEditingController();
//   final _password = TextEditingController();
//
//   void _login() {
//     BlocProvider.of<AuthBloc>(context).add(LoginRequested(_email.text.trim(), _password.text.trim()));
//   }
//
//   @override Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Login")),
//       body: Padding(
//         padding: EdgeInsets.all(16),
//         child: Column(children: [
//           TextField(controller: _email, decoration: InputDecoration(labelText: "Email")),
//           SizedBox(height: 12),
//           TextField(controller: _password, decoration: InputDecoration(labelText: "Password"), obscureText: true),
//           SizedBox(height: 20),
//           BlocConsumer<AuthBloc, AuthState>(
//             listener: (ctx, state) {
//               if (state is AuthSuccess) {
//                 final data = state.data;
//                 final id = data['userId'] ?? data['userId'];
//                 Navigator.pushReplacementNamed(context, '/feed', arguments: id ?? 1);
//               } else if (state is AuthFailure) {
//                 ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
//               }
//             },
//             builder: (ctx, state) {
//               if (state is AuthLoading) return CircularProgressIndicator();
//               return ElevatedButton(onPressed: _login, child: Text("Login"));
//             },
//           ),
//           TextButton(onPressed: () => Navigator.pushNamed(context, '/signup'), child: Text("Create account"))
//         ]),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

//
// class LoginScreen extends StatefulWidget {
//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }
//
// class _LoginScreenState extends State<LoginScreen> {
//   final _email = TextEditingController();
//   final _password = TextEditingController();
//
//   void _login() async {
//     BlocProvider.of<AuthBloc>(context).add(
//       LoginRequested(_email.text.trim(), _password.text.trim()),
//     );
//   }
//
//   // Save logged-in user info
//   Future<void> _saveUserInfo(Map<String, dynamic> data) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setInt('userId', data['userId']);
//     await prefs.setString('fullname', data['fullname'] ?? '');
//     await prefs.setString('email', data['email'] ?? '');
//     await prefs.setString('profilePic', data['profilePic'] ?? '');
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Login")),
//       body: Padding(
//         padding: EdgeInsets.all(16),
//         child: Column(children: [
//           TextField(controller: _email, decoration: InputDecoration(labelText: "Email")),
//           SizedBox(height: 12),
//           TextField(controller: _password, decoration: InputDecoration(labelText: "Password"), obscureText: true),
//           SizedBox(height: 20),
//           BlocConsumer<AuthBloc, AuthState>(
//             listener: (ctx, state) async {
//               if (state is AuthSuccess) {
//                 final data = state.data;
//                 await _saveUserInfo(data); // Save info to SharedPreferences
//                 final id = data['userId'];
//                 Navigator.pushReplacementNamed(context, '/feed', arguments: id ?? 1);
//               } else if (state is AuthFailure) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(content: Text(state.message)),
//                 );
//               }
//             },
//             builder: (ctx, state) {
//               if (state is AuthLoading) return CircularProgressIndicator();
//               return ElevatedButton(onPressed: _login, child: Text("Login"));
//             },
//           ),
//           TextButton(onPressed: () => Navigator.pushNamed(context, '/signup'), child: Text("Create account"))
//         ]),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/api_service.dart';
import '../../services/connectivity_service.dart';
import '../../common/constants.dart';
import '../widgets/app_states.dart';


class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _googleLoading = false;

  void _login() async {
    print("📤 Sending login:");
    print("Email: ${_email.text}");
    print("Password: ${_password.text}");


    BlocProvider.of<AuthBloc>(context).add(
      LoginRequested(_email.text.trim(), _password.text.trim()),
    );
  }

  Future<void> _saveUserInfo(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('userId', data['userId']);
    await prefs.setString('fullname', data['fullname'] ?? '');
    await prefs.setString('email', data['email'] ?? '');
    await prefs.setString('profilePic', data['profilePic'] ?? '');
  }

  Future<void> _getFcmTokenAndSend(int userId) async {
    String? token = await FirebaseMessaging.instance.getToken();

    print("🔥 FCM TOKEN: $token");

    if (token != null) {
      await ApiService().post(
        '/auth/save-token',
        data: {
          "userId": userId,   // ✅ VERY IMPORTANT
          "fcmToken": token,
        },
      );
    }
  }

  /// Backend tells us where the user is in onboarding:
  /// complete_profile -> upload_photos -> selfie -> (manual_review) -> home
  void _routeByNextStep(Map<String, dynamic> data) {
    final int userId = data['userId'];
    String step = data['next_step'] ?? 'home';

    switch (step) {
      case 'complete_profile':
        Navigator.pushReplacementNamed(context, '/complete-profile',
            arguments: userId);
        break;
      case 'upload_photos':
        Navigator.pushReplacementNamed(context, '/upload',
            arguments: {'userId': userId, 'onboarding': true});
        break;
      case 'selfie':
      case 'manual_review':
      case 'rejected':
        Navigator.pushReplacementNamed(context, '/selfie-verification',
            arguments: {'userId': userId, 'onboarding': true});
        break;
      default:
        Navigator.pushReplacementNamed(context, '/feed', arguments: userId);
    }
  }
  Future<void> _googleLogin() async {
    if (_googleLoading) return;

    final connected = await ConnectivityService().checkConnection();
    if (!connected) {
      if (mounted) showOfflineSnackBar(context);
      return;
    }

    setState(() => _googleLoading = true);
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        if (mounted) setState(() => _googleLoading = false);
        return;
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential =
      await FirebaseAuth.instance.signInWithCredential(credential);

      final firebaseToken = await userCredential.user?.getIdToken(true);
      print("🔑 TOKEN IS NULL?: ${firebaseToken == null}, LEN: ${firebaseToken?.length}");

      if (firebaseToken == null || firebaseToken.isEmpty) {
        throw Exception("Firebase ID token is empty");
      }

      final api = ApiService();
      api.setAuthToken(firebaseToken);

      final response = await api.post('/auth/firebase-login');

      final data = response.data;
      await _saveUserInfo(data);
      await _getFcmTokenAndSend(data['userId']);

      if (!mounted) return;
      _routeByNextStep(data);
    } on DioException catch (e) {
      print("❌ URL: ${e.requestOptions.uri}");
      print("❌ SENT HEADERS: ${e.requestOptions.headers}");
      print("❌ Google Login 401/Dio Status: ${e.response?.statusCode}");
      print("❌ Backend Response: ${e.response?.data}");
      if (mounted) {
        if (ConnectivityService.isNetworkError(e)) {
          showOfflineSnackBar(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                e.response?.data?['error'] ?? "Google sign-in failed. Please try again.",
              ),
            ),
          );
        }
      }
    } catch (e) {
      print("❌ Google Login Error: $e");
      if (mounted) {
        if (ConnectivityService.isNetworkError(e)) {
          showOfflineSnackBar(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Google sign-in failed. Please try again.")),
          );
        }
      }
    } finally {
      if (mounted) setState(() => _googleLoading = false);
    }
  }
  // Future<void> _googleLogin() async {
  //   try {
  //
  //     final googleUser = await GoogleSignIn().signIn();
  //
  //     if (googleUser == null) return;
  //
  //     final googleAuth = await googleUser.authentication;
  //
  //     final credential = GoogleAuthProvider.credential(
  //       accessToken: googleAuth.accessToken,
  //       idToken: googleAuth.idToken,
  //     );
  //
  //     final userCredential =
  //     await FirebaseAuth.instance.signInWithCredential(
  //       credential,
  //     );
  //
  //     final firebaseToken =
  //     await userCredential.user!.getIdToken();
  //
  //     final response = await ApiService().post(
  //       '/auth/firebase-login',
  //       options: Options(
  //         headers: {
  //           "Authorization": "Bearer $firebaseToken",
  //         },
  //       ),
  //     );
  //
  //     final data = response.data;
  //
  //     await _saveUserInfo(data);
  //
  //     await _getFcmTokenAndSend(data['userId']);
  //
  //     // context.read<AuthBloc>().add(
  //     //   LoginSuccessEvent(data),
  //     // );
  //
  //     if (!mounted) return;
  //     _routeByNextStep(data);
  //
  //   } catch (e) {
  //
  //     print("❌ Google Login Error: $e");
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(content: Text("Google sign-in failed. Please try again.")),
  //       );
  //     }
  //   }
  // }
  //27/5/2026
  // Future<void> _googleLogin() async {
  //   try {
  //     final googleUser = await GoogleSignIn().signIn();
  //     if (googleUser == null) return;
  //
  //     final googleAuth = await googleUser.authentication;
  //
  //     final credential = GoogleAuthProvider.credential(
  //       accessToken: googleAuth.accessToken,
  //       idToken: googleAuth.idToken,
  //     );
  //
  //     final userCredential =
  //     await FirebaseAuth.instance.signInWithCredential(credential);
  //
  //     final firebaseToken =
  //     await userCredential.user!.getIdToken();
  //
  //     print("🔥 FIREBASE TOKEN: $firebaseToken");
  //
  //     final response = await ApiService().post(
  //       '/auth/firebase-login',
  //       options: Options(
  //         headers: {
  //           "Authorization": "Bearer $firebaseToken",
  //         },
  //       ),
  //     );
  //
  //     final data = response.data;
  //
  //     // ✅ SAVE USER
  //     await _saveUserInfo(data);
  //
  //
  //     await _getFcmTokenAndSend(data['userId']);
  //     // 🔥 VERY IMPORTANT (THIS FIXES YOUR CHAT ISSUE)
  //     context.read<AuthBloc>().add(LoginSuccessEvent(data));
  //
  //     // ✅ NAVIGATE
  //     Navigator.pushReplacementNamed(
  //       context,
  //       '/feed',
  //       arguments: data['userId'],
  //     );
  //
  //   } catch (e) {
  //     print("❌ Google Login Error: $e");
  //   }
  // }
  // Future<void> _googleLogin() async {
  //   try {
  //     final googleUser = await GoogleSignIn().signIn();
  //     if (googleUser == null) return;
  //
  //     final googleAuth = await googleUser.authentication;
  //
  //     // 🔥 Convert to Firebase credential
  //     final credential = GoogleAuthProvider.credential(
  //       accessToken: googleAuth.accessToken,
  //       idToken: googleAuth.idToken,
  //     );
  //
  //     // 🔥 Sign in with Firebase
  //     final userCredential =
  //     await FirebaseAuth.instance.signInWithCredential(credential);
  //
  //     // 🔥 NOW get Firebase ID token (IMPORTANT)
  //     final firebaseToken =
  //     await userCredential.user!.getIdToken();
  //
  //     print("🔥 FIREBASE TOKEN: $firebaseToken");
  //
  //     // ✅ Send THIS token to backend
  //     final response = await ApiService().post(
  //       '/auth/firebase-login',
  //       options: Options(
  //         headers: {
  //           "Authorization": "Bearer $firebaseToken",
  //         },
  //       ),
  //     );
  //
  //     final data = response.data;
  //
  //     await _saveUserInfo(data);
  //
  //     Navigator.pushReplacementNamed(
  //       context,
  //       '/feed',
  //       arguments: data['userId'],
  //     );
  //
  //   } catch (e) {
  //     print("❌ Google Login Error: $e");
  //   }
  // }
  @override
  // Widget build(BuildContext context) {
  //   return Scaffold(
  //     body: Stack(
  //       children: [
  //         // Background gradient
  //         Container(
  //           decoration: BoxDecoration(
  //             gradient: LinearGradient(
  //               colors: [Colors.pinkAccent, Colors.deepPurpleAccent],
  //               begin: Alignment.topLeft,
  //               end: Alignment.bottomRight,
  //             ),
  //           ),
  //         ),
  //         // Semi-transparent overlay
  //         Container(color: Colors.black.withOpacity(0.2)),
  //         SafeArea(
  //           child: Center(
  //             child: SingleChildScrollView(
  //               padding: EdgeInsets.symmetric(horizontal: 32),
  //               child: Column(
  //                 mainAxisAlignment: MainAxisAlignment.center,
  //                 children: [
  //                   Text(
  //                     "Welcome Back",
  //                     style: TextStyle(
  //                       color: Colors.white,
  //                       fontSize: 32,
  //                       fontWeight: FontWeight.bold,
  //                     ),
  //                   ),
  //                   SizedBox(height: 16),
  //                   Text(
  //                     "Login to continue swiping",
  //                     style: TextStyle(color: Colors.white70, fontSize: 16),
  //                   ),
  //                   SizedBox(height: 40),
  //
  //                   // Email input
  //                   _buildInputField(
  //                     controller: _email,
  //                     hintText: "Email",
  //                     icon: Icons.email_outlined,
  //                   ),
  //                   SizedBox(height: 20),
  //
  //                   // Password input
  //                   _buildInputField(
  //                     controller: _password,
  //                     hintText: "Password",
  //                     icon: Icons.lock_outline,
  //                     obscureText: true,
  //                   ),
  //                   SizedBox(height: 30),
  //
  //                   // Login button
  //                   BlocConsumer<AuthBloc, AuthState>(
  //                     listener: (ctx, state) async {
  //                       if (state is AuthSuccess) {
  //                         final data = state.data;
  //                         await _saveUserInfo(data);
  //                         final id = data['userId'];
  //                         Navigator.pushReplacementNamed(
  //                             context, '/feed',
  //                             arguments: id ?? 1);
  //                       } else if (state is AuthFailure) {
  //                         ScaffoldMessenger.of(context).showSnackBar(
  //                           SnackBar(content: Text(state.message)),
  //                         );
  //                       }
  //                     },
  //                     builder: (ctx, state) {
  //                       if (state is AuthLoading)
  //                         return CircularProgressIndicator(
  //                           color: Colors.white,
  //                         );
  //                       return ElevatedButton(
  //                         onPressed: _login,
  //                         style: ElevatedButton.styleFrom(
  //                           backgroundColor: Colors.white,
  //                           foregroundColor: Colors.pinkAccent,
  //                           minimumSize: Size(double.infinity, 55),
  //                           shape: RoundedRectangleBorder(
  //                             borderRadius: BorderRadius.circular(30),
  //                           ),
  //                         ),
  //                         child: Text(
  //                           "Login",
  //                           style: TextStyle(
  //                               fontSize: 18, fontWeight: FontWeight.bold),
  //                         ),
  //                       );
  //                     },
  //                   ),
  //
  //                   SizedBox(height: 20),
  //
  //                   // Signup
  //                   Row(
  //                     mainAxisAlignment: MainAxisAlignment.center,
  //                     children: [
  //                       Text("Don't have an account?",
  //                           style: TextStyle(color: Colors.white70)),
  //                       TextButton(
  //                         onPressed: () =>
  //                             Navigator.pushNamed(context, '/signup'),
  //                         child: Text(
  //                           "Sign Up",
  //                           style: TextStyle(
  //                               color: Colors.white,
  //                               fontWeight: FontWeight.bold),
  //                         ),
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
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.accent, width: 1.5),
                    ),
                    child: Image.asset(
                      'assets/images/splash_logo.png',
                      width: 68,
                      height: 68,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    "Welcome Back",
                    style: TextStyle(
                      color: AppColors.background,
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      fontFamilyFallback: AppColors.serif,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Find your perfect match",
                    style: TextStyle(
                      color: AppColors.creamDeep,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Form card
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
                        if (EMAIL_AUTH_ENABLED) ...[
                        _buildInputField(
                          controller: _email,
                          hintText: "Email",
                          icon: Icons.email_outlined,
                        ),
                        const SizedBox(height: 16),
                        _buildInputField(
                          controller: _password,
                          hintText: "Password",
                          icon: Icons.lock_outline,
                          obscureText: true,
                        ),
                        const SizedBox(height: 24),

                        BlocConsumer<AuthBloc, AuthState>(
                          listener: (ctx, state) async {
                            if (state is AuthSuccess && !state.isSignup) {
                              final data = state.data;

                              await _saveUserInfo(data);

                              await _getFcmTokenAndSend(data['userId']);
                              if (!mounted) return;

                              Navigator.pushReplacementNamed(
                                context,
                                '/feed',
                                arguments: data['userId'],
                              );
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
                              onPressed: _login,
                              child: const Text("Login"),
                            );
                          },
                        ),

                        const SizedBox(height: 18),
                        Row(
                          children: const [
                            Expanded(child: Divider()),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text("or",
                                  style:
                                      TextStyle(color: AppColors.textMuted)),
                            ),
                            Expanded(child: Divider()),
                          ],
                        ),
                        const SizedBox(height: 18),
                        ],

                        if (_googleLoading)
                          const SizedBox(
                            height: 54,
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primary,
                              ),
                            ),
                          )
                        else
                          OutlinedButton.icon(
                            onPressed: _googleLogin,
                            icon: Container(
                              width: 24,
                              height: 24,
                              decoration: const BoxDecoration(
                                color: AppColors.creamDeep,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                "G",
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            label: const Text("Continue with Google"),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.textDark,
                              backgroundColor: AppColors.surface,
                              side: const BorderSide(color: AppColors.border),
                            ),
                          ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.verified_user_outlined,
                              size: 14,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: () => Navigator.pushNamed(
                                context,
                                '/privacy-policy',
                              ),
                              child: const Text(
                                "Verified community • Privacy Policy",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  if (EMAIL_AUTH_ENABLED) ...[
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Don't have an account?",
                        style: TextStyle(color: Colors.white70),
                      ),
                      TextButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/signup'),
                        style: TextButton.styleFrom(
                            foregroundColor: Colors.white),
                        child: const Text(
                          "Sign Up",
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
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      style: const TextStyle(color: AppColors.textDark),
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: Icon(icon),
      ),
    );
  }

  // Widget _buildInputField(
  //     {required TextEditingController controller,
  //       required String hintText,
  //       required IconData icon,
  //       bool obscureText = false}) {
  //   return TextField(
  //     controller: controller,
  //     obscureText: obscureText,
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

