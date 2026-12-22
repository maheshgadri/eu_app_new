import 'package:flutter/material.dart';
import '../../common/legal_config.dart';
import '../theme/app_theme.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const app = LegalConfig.appName;

    final sections = <_Section>[
      _Section("1. Who we are",
          "${LegalConfig.companyName} (\"we\", \"us\") operates $app. This policy explains what personal data we collect, why we use it, and the choices you have. Website: ${LegalConfig.websiteUrl} (${LegalConfig.companyAddress}). Privacy contact: ${LegalConfig.privacyEmail}."),
      _Section("2. Who can use $app",
          "$app is only for people aged 18 or older. We do not knowingly collect data from anyone under 18. If we learn that a user is under 18, we delete the account."),
      _Section("3. Data we collect", """
• Account data: your name and email address from Google Sign-In.
• Profile data you provide: date of birth, gender, who you are looking for, marital status, height, weight, about me, interests, job, education, lifestyle details.
• Photos: the profile photos you upload.
• Selfie for verification: a live selfie you take so we can check you are the person in your main profile photo. This is biometric data (see section 5).
• Approximate location: your country, estimated from your IP address when you sign up.
• Activity: your likes, matches, blocks, profile visits, and messages you send in the app.
• Device data: a push-notification token (Firebase Cloud Messaging), device type, and basic diagnostic information.
• Advertising data: if ads are shown, our ad partner may use your device advertising ID."""),
      _Section("4. How we use your data", """
• To create your account and show your profile to other verified users.
• To suggest and show matches and let you chat.
• To verify that profiles belong to real people and to keep the community safe (fraud, fake-profile and scam prevention).
• To send notifications such as new messages, matches and verification results.
• To provide support, enforce our rules, and comply with the law.
• To show ads and measure how the app is used."""),
      _Section("5. Selfie verification (biometric data)", """
When you verify your profile, we compare a selfie you take with your main profile photo using face-matching software on our server. This creates a mathematical face comparison for that moment only.
• We ask for your explicit consent before processing your selfie. You can decline, but you will not be able to make your profile visible to others.
• The selfie is stored in a private location that is not publicly accessible.
• We delete the selfie immediately after the automatic check. If the check cannot be completed and your profile is sent for manual review, the last selfie is kept only until a reviewer has made a decision, then deleted.
• We do not sell biometric data and do not use it for advertising.
• Your profile photos are shown to other users as part of your profile."""),
      _Section("6. Legal bases (EU/UK users)", """
We process your data based on: performing our contract with you (running your account and matching); your consent (selfie/biometric data, location, optional profile details, notifications, personalised ads); our legitimate interests (safety, fraud prevention, improving the app); and legal obligations."""),
      _Section("7. Who we share data with", """
• Other users: your profile information and photos are visible to other verified users. Messages are visible to the person you send them to.
• Service providers who help us run the app: Google / Firebase (sign-in, push notifications, infrastructure), hosting and database providers, and advertising partners (Google AdMob). They may only use data to provide their services to us.
• Authorities or advisers, where required by law or to protect rights and safety.
We do not sell your personal data."""),
      _Section("8. International transfers",
          "Some providers (such as Google) may process data outside your country, including outside the EU/UK. Where this happens we rely on appropriate safeguards such as standard contractual clauses."),
      _Section("9. How long we keep data", """
• Profile, photos and chats: until you delete your account.
• Selfies: deleted right after the check, or after manual review (see section 5).
• Blocks, reports and safety records: kept for as long as needed to protect users and prevent repeat abuse, then deleted.
• After you delete your account we remove or anonymise your data, except where we must keep it by law."""),
      _Section("10. Your rights", """
Depending on where you live, you can: access your data, correct it, delete it, restrict or object to processing, withdraw consent at any time, and receive a copy of your data. You can edit most profile details in the app (Profile > Edit). To use other rights, or to delete your account, email ${LegalConfig.privacyEmail}. EU/UK users can also complain to their local data protection authority."""),
      _Section("11. Security",
          "We use measures such as encrypted connections (HTTPS), restricted access to private data, and private storage for verification selfies. No system is perfectly secure, so please use a strong Google account password and do not share your login."),
      _Section("12. Safety reminder",
          "Never send money or share financial details with someone you meet in the app. Report suspicious profiles using the report/block options."),
      _Section("13. Changes to this policy",
          "We may update this policy. If we make important changes we will tell you in the app. The date at the top shows when it was last updated."),
      _Section("14. Contact us",
          "Questions about privacy? Email ${LegalConfig.privacyEmail} or write to ${LegalConfig.companyName}, ${LegalConfig.companyAddress}."),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Privacy Policy"), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            "Privacy Policy",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            "Last updated: ${LegalConfig.lastUpdated}",
            style: TextStyle(color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
          for (final s in sections) ...[
            Text(
              s.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              s.body.trim(),
              style: const TextStyle(height: 1.45, color: AppColors.textDark),
            ),
            const SizedBox(height: 18),
          ],
        ],
      ),
    );
  }
}

class _Section {
  final String title;
  final String body;
  const _Section(this.title, this.body);
}
