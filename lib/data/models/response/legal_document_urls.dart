class LegalDocumentUrls {
  final String privacyPolicyUrl;
  final String termsAndConditionsUrl;

  const LegalDocumentUrls({
    required this.privacyPolicyUrl,
    required this.termsAndConditionsUrl,
  });

  factory LegalDocumentUrls.fromJson(Map<String, dynamic> json) {
    return LegalDocumentUrls(
      privacyPolicyUrl: (json['privacyPolicyUrl'] ?? '').toString().trim(),
      termsAndConditionsUrl:
          (json['termsAndConditionsUrl'] ?? '').toString().trim(),
    );
  }
}
