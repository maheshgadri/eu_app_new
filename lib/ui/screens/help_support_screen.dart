import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../common/legal_config.dart';
import '../theme/app_theme.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const _faqs = <List<String>>[
    [
      "Why do I need to verify my profile?",
      "Verification confirms you are a real person and that your photos are really you. Only verified profiles are shown to other people, and only verified users can like and chat. This helps keep the community safe from fake accounts and scams."
    ],
    [
      "How does selfie verification work?",
      "You take a live selfie and we compare it with your main (first) profile photo. You have up to 7 attempts. If it still doesn't match, your profile is sent for manual review, which usually takes about 24 hours."
    ],
    [
      "My verification failed. What should I do?",
      "• Use good lighting and face the camera.\n• Remove sunglasses, masks and heavy filters.\n• Make sure your main profile photo clearly shows only your face.\nIf your main photo is wrong, tap \"Change photo\" on the verification screen and upload a clear photo of yourself."
    ],
    [
      "Why isn't my profile visible to others?",
      "Your profile becomes visible after you complete your profile, upload photos and pass selfie verification. If your verification is under review, it will become visible once approved."
    ],
    [
      "How do I edit my profile or photos?",
      "Open Profile from the menu and tap Edit. Note: if you change your main photo you may be asked to verify again."
    ],
    [
      "How do I block or report someone?",
      "Open the person's profile or chat and use the block option. Blocked users can no longer see or message you. If someone is behaving badly, contact support with their name so we can review."
    ],
    [
      "How do I delete my account and data?",
      "Email ${LegalConfig.privacyEmail} from the email you signed up with and ask us to delete your account. We will remove your profile, photos and messages, except where the law requires us to keep some records."
    ],
    [
      "Can I sign in with email and password?",
      "Right now $_app uses Google Sign-In only. Email sign-up may be added later."
    ],
  ];

  static const _app = LegalConfig.appName;

  static const _safetyTips = <String>[
    "Never send money, gift cards or crypto to someone you met in the app, however good their story.",
    "Be careful if someone quickly asks to move to WhatsApp, Telegram or another app.",
    "Do not share your address, workplace, bank or ID details early on.",
    "Meet in a public place, tell a friend where you are going, and arrange your own transport.",
    "Do a video call before meeting. Be wary of anyone who always avoids it.",
    "Block and report anyone who makes you uncomfortable or asks for money.",
  ];

  void _copyEmail(BuildContext context) {
    Clipboard.setData(const ClipboardData(text: LegalConfig.supportEmail));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Support email copied")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Help & Support"), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ---------- Contact ----------
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Contact support",
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Need help with verification, your account or a problem with another user? Email us and include your name and the email you signed up with. We usually reply within 1–2 working days.",
                  style: TextStyle(height: 1.4),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.email_outlined, color: AppColors.primary),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: SelectableText(
                        LegalConfig.supportEmail,
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    IconButton(
                      tooltip: "Copy",
                      icon: const Icon(Icons.copy),
                      onPressed: () => _copyEmail(context),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: const [
                    Icon(Icons.language_outlined, color: AppColors.primary),
                    SizedBox(width: 10),
                    Expanded(
                      child: SelectableText(
                        LegalConfig.websiteUrl,
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // ---------- FAQ ----------
          const _Heading("Frequently asked questions"),
          _card(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final f in _faqs)
                  Theme(
                    data: Theme.of(context)
                        .copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                      childrenPadding:
                          const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      title: Text(
                        f[0],
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      children: [Text(f[1], style: const TextStyle(height: 1.4))],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // ---------- Safety ----------
          const _Heading("Safety tips"),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final tip in _safetyTips)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.shield_outlined,
                            size: 18, color: AppColors.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(tip, style: const TextStyle(height: 1.4)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // ---------- Legal ----------
          const _Heading("Legal"),
          _card(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading:
                  const Icon(Icons.privacy_tip_outlined, color: AppColors.primary),
              title: const Text("Privacy Policy"),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pushNamed(context, '/privacy-policy'),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  static Widget _card({required Widget child, EdgeInsets? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: child,
    );
  }
}

class _Heading extends StatelessWidget {
  final String text;
  const _Heading(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
      );
}
