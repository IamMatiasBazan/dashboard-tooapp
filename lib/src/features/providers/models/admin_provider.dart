class AdminProviderLocality {
  const AdminProviderLocality({required this.id, required this.name});
  final String id;
  final String name;

  factory AdminProviderLocality.fromJson(Map<String, Object?> json) =>
      AdminProviderLocality(
        id: json['id']! as String,
        name: json['name']! as String,
      );
}
class AdminProviderCategory {
  const AdminProviderCategory({required this.id, required this.name});
  final String id;
  final String name;

  factory AdminProviderCategory.fromJson(Map<String, Object?> json) =>
      AdminProviderCategory(
        id: json['id']! as String,
        name: json['name']! as String,
      );
}

class AdminProvider {
  const AdminProvider({
    required this.id,
    required this.userId,
    required this.firstName,
    required this.lastName,
    this.phone,
    required this.isAccountActive,
    required this.isAvailable,
    required this.primaryCategory,
    required this.secondaryCategories,
    required this.experienceYears,
    this.email,
    this.locality,
    this.bio,
    this.isMatriculado = false,
    this.matriculaNumber,
    this.coverageRadiusKm,
    this.minPrice,
    this.chargesConsultation = false,
    this.consultationPrice,
    this.issuesInvoice = false,
    this.invoiceType,
    this.membershipTierName,
    this.trialStartedAt,
    this.trialEndsAt,
    this.paidUntil,
  });

  final String id;
  final String userId;
  final String firstName;
  final String lastName;
  final String? phone;
  final String? email;
  final bool isAccountActive;
  final bool isAvailable;
  final AdminProviderCategory? primaryCategory;
  final List<AdminProviderCategory> secondaryCategories;
  final AdminProviderLocality? locality;
  final String? bio;
  final int experienceYears;
  final bool isMatriculado;
  final String? matriculaNumber;
  final int? coverageRadiusKm;
  final int? minPrice;
  final bool chargesConsultation;
  final int? consultationPrice;
  final bool issuesInvoice;
  final String? invoiceType;
  final String? membershipTierName;
  final DateTime? trialStartedAt;
  final DateTime? trialEndsAt;
  final DateTime? paidUntil;

  String get fullName => '$firstName $lastName'.trim();

  factory AdminProvider.fromJson(Map<String, Object?> json) {
    final user = json['user']! as Map<String, Object?>;
    final primary = json['primaryCategory'];
    final rawLocality = user['locality'];
    final secondary = json['secondaryCategories'] as List<Object?>? ?? const [];
    final rawTier = json['membershipTier'];
    return AdminProvider(
      id: json['id']! as String,
      userId: user['id']! as String,
      firstName: user['firstName']! as String,
      lastName: user['lastName']! as String,
      phone: user['phone'] as String?,
      email: user['email'] as String?,
      isAccountActive: user['isAccountActive']! as bool,
      isAvailable: json['isAvailable']! as bool,
      primaryCategory: primary is Map<String, Object?> ? AdminProviderCategory.fromJson(primary) : null,
      secondaryCategories: secondary
          .whereType<Map<String, Object?>>()
          .map(
            (item) => AdminProviderCategory.fromJson(
              item['category']! as Map<String, Object?>,
            ),
          )
          .toList(growable: false),
      locality: rawLocality is Map<String, Object?>
          ? AdminProviderLocality.fromJson(rawLocality)
          : null,
      bio: json['bio'] as String?,
      experienceYears: json['experienceYears'] as int? ?? 0,
      isMatriculado: json['isMatriculado'] as bool? ?? false,
      matriculaNumber: json['matriculaNumber'] as String?,
      coverageRadiusKm: json['coverageRadiusKm'] as int?,
      minPrice: json['minPrice'] as int?,
      chargesConsultation: json['chargesConsultation'] as bool? ?? false,
      consultationPrice: json['consultationPrice'] as int?,
      issuesInvoice: json['issuesInvoice'] as bool? ?? false,
      invoiceType: json['invoiceType'] as String?,
      membershipTierName: rawTier is Map<String, Object?>
          ? rawTier['name'] as String?
          : null,
      trialStartedAt: DateTime.tryParse(
        json['trialStartedAt'] as String? ?? '',
      ),
      trialEndsAt: DateTime.tryParse(json['trialEndsAt'] as String? ?? ''),
      paidUntil: DateTime.tryParse(json['paidUntil'] as String? ?? ''),
    );
  }
}

class AdminPortfolioImage {
  const AdminPortfolioImage({
    required this.id,
    required this.imageUrl,
    required this.isVisible,
    required this.createdAt,
  });
  final String id;
  final String imageUrl;
  final bool isVisible;
  final DateTime? createdAt;

  factory AdminPortfolioImage.fromJson(Map<String, Object?> json) =>
      AdminPortfolioImage(
        id: json['id']! as String,
        imageUrl: json['imageUrl']! as String,
        isVisible: !(json['isHidden']! as bool),
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
      );
}
