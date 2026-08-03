import 'package:flutter/material.dart';

class PromoterPrivacyPolicyPage extends StatelessWidget {
  const PromoterPrivacyPolicyPage({super.key});

  static const _sections = <(String, String)>[
    ('1. Information We Collect', 'We may collect:\n• Name\n• Mobile Number\n• Email Address\n• Profile Photo, if provided\n• Device Information\n• App Usage Information'),
    ('2. How We Use Your Information', 'We use your information to:\n• Create and manage your account\n• Authenticate login\n• Process promoter earnings and settlements\n• Provide customer support\n• Improve our services\n• Send important notifications'),
    ('3. Payments', 'Filmytell Partner displays wallet balances, earnings, and withdrawal history.\n\nPayment transactions are securely processed using trusted payment providers. We do not store complete debit or credit card information.'),
    ('4. Data Sharing', 'We do not sell personal information. Information may be shared only:\n• To provide app functionality\n• With payment service providers\n• When required by law'),
    ('5. Data Security', 'We use industry-standard security measures to protect user information from unauthorized access, alteration, or disclosure.'),
    ('6. Third-Party Services', 'The application may use Firebase, Google Play Services, and payment gateway providers. Each service has its own privacy policy.'),
    ('7. Account Deletion', 'Users can request account deletion by contacting our support team. After verification, account information will be deleted according to applicable legal requirements.'),
    ("8. Children's Privacy", 'Filmytell Partner is not intended for children under 13 years of age. We do not knowingly collect information from children.'),
    ('9. Changes to this Privacy Policy', 'We may update this Privacy Policy periodically. Changes will be published on this page.'),
    ('10. Contact Us', 'Filmytell\nEmail: support@filmytell.com\nWebsite: https://filmytell.com'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: SelectionArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          children: [
            Text('Privacy Policy', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('Effective Date: July 08, 2026', style: theme.textTheme.bodySmall),
            const SizedBox(height: 24),
            const Text('Welcome to Filmytell Partner.\n\nThis Privacy Policy explains how Filmytell Partner collects, uses, and protects your information when you use our mobile application.'),
            const SizedBox(height: 12),
            for (final section in _sections) ...[
              const SizedBox(height: 20),
              Text(section.$1, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(section.$2, style: theme.textTheme.bodyLarge?.copyWith(height: 1.5)),
            ],
            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }
}
