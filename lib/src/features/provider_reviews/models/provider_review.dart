Map<String, Object?> _map(Object? value) =>
    value == null ? const {} : Map<String, Object?>.from(value as Map);

class ProviderReviewItem {
  ProviderReviewItem.fromJson(Map<String, Object?> json)
    : id = json['id'] as String,
      userId = _map(json['user'])['id'] as String? ?? '',
      name =
          '${_map(json['user'])['firstName'] ?? ''} ${_map(json['user'])['lastName'] ?? ''}'
              .trim(),
      category =
          _map(json['primaryCategory'])['name'] as String? ?? 'Sin categoría',
      submittedAt = DateTime.tryParse(json['submittedAt'] as String? ?? '');
  final String id, userId, name, category;
  final DateTime? submittedAt;
}

class ReviewIdentity {
  ReviewIdentity.fromJson(Map<String, Object?> json)
    : firstName = json['firstName'] as String?,
      lastName = json['lastName'] as String?,
      dni = json['dni'] as String?,
      email = json['email'] as String?,
      phone = json['phone'] as String?,
      documentAddress = json['documentAddress'] as String?,
      documentLocality = json['documentLocality'] as String?;
  final String? firstName,
      lastName,
      dni,
      email,
      phone,
      documentAddress,
      documentLocality;
}

class ReviewProfessionalProfile {
  ReviewProfessionalProfile.fromJson(Map<String, Object?> json)
    : bio = json['bio'] as String?,
      experienceYears = json['experienceYears'] as int?,
      matriculaNumber = json['matriculaNumber'] as String?,
      isMatriculado = json['isMatriculado'] == true;
  final String? bio, matriculaNumber;
  final int? experienceYears;
  final bool isMatriculado;
}

class ReviewHistoryEntry {
  ReviewHistoryEntry.fromJson(Map<String, Object?> json)
    : action = json['action'] as String,
      createdAt = DateTime.parse(json['createdAt'] as String),
      reason = json['reason'] as String?;
  final String action;
  final DateTime createdAt;
  final String? reason;
}

class ProviderReviewDetail {
  ProviderReviewDetail.fromJson(Map<String, Object?> json)
    : primaryCategoryName = _map(_map(json['profile'])['primaryCategory'])['name'] as String?,
      primaryCategoryStatus = _map(_map(json['profile'])['primaryCategory'])['status'] as String?,
      identity = ReviewIdentity.fromJson(_map(json['identity'])),
      profile = ReviewProfessionalProfile.fromJson(_map(json['profile'])),
      avatarUrl = _map(json['avatar'])['url'] as String?,
      status = json['status'] as String,
      submittedAt = json['submittedAt'] as String?,
      missingFields = List<String>.from(json['missingFields'] as List),
      history = (json['history'] as List)
          .map((v) => ReviewHistoryEntry.fromJson(_map(v)))
          .toList();
  final ReviewIdentity identity;
  final ReviewProfessionalProfile profile;
  final String? avatarUrl, submittedAt, primaryCategoryName, primaryCategoryStatus;
  final String status;
  final List<String> missingFields;
  final List<ReviewHistoryEntry> history;
}

class ProviderReviewPage {
  const ProviderReviewPage({required this.items, required this.total});
  final List<ProviderReviewItem> items;
  final int total;
}
