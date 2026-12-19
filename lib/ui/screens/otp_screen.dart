import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_states.dart';
import '../../services/connectivity_service.dart';

class OtpScreen extends StatefulWidget {
  final String phoneOrEmail;

  const OtpScreen({super.key, required this.phoneOrEmail});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> otpControllers =
  List.generate(6, (index) => TextEditingController());

  bool loading = false;

  String get otp =>
      otpControllers.map((c) => c.text.trim()).join();

  void verifyOtp() async {
    if (otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter 6 digit OTP")),
      );
      return;
    }

    final online = await ConnectivityService().checkConnection();
    if (!mounted) return;
    if (!online) {
      showOfflineSnackBar(context);
      return;
    }

    setState(() => loading = true);

    try {
      // 👉 CALL YOUR API HERE
      // await ApiService().post("/auth/verify-otp", data: {
      //   "identifier": widget.phoneOrEmail,
      //   "otp": otp
      // });

      await Future.delayed(const Duration(seconds: 2)); // mock API
      if (!mounted) return;

      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("OTP Verified Successfully")),
      );

      Navigator.pushReplacementNamed(context, "/login");
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Verification failed")),
      );
    }
  }

  Future<void> resendOtp() async {
    final online = await ConnectivityService().checkConnection();
    if (!mounted) return;
    if (!online) {
      showOfflineSnackBar(context);
      return;
    }
    // 👉 CALL resend API
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("OTP Resent")),
    );
  }

  Widget otpBox(int index) {
    return Container(
      width: 45,
      height: 55,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Colors.white.withValues(alpha: 0.18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: TextField(
        controller: otpControllers[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        style: TextStyle(color: Colors.white, fontSize: 18),
        decoration: InputDecoration(
          counterText: "",
          border: InputBorder.none,
        ),
        onChanged: (value) {
          if (value.isNotEmpty && index < 5) {
            FocusScope.of(context).nextFocus();
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primaryLight,
              AppColors.primary,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "OTP Verification",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 10),

                Text(
                  "Enter OTP sent to ${widget.phoneOrEmail}",
                  style: TextStyle(color: Colors.white70),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 40),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(6, (i) => otpBox(i)),
                ),

                SizedBox(height: 30),

                loading
                    ? CircularProgressIndicator(color: Colors.white)
                    : ElevatedButton(
                  onPressed: verifyOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Color(0xFF5A0016),
                    minimumSize: Size(double.infinity, 50),
                  ),
                  child: Text("Verify OTP"),
                ),

                SizedBox(height: 20),

                TextButton(
                  onPressed: resendOtp,
                  child: Text(
                    "Resend OTP",
                    style: TextStyle(color: Colors.white),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}