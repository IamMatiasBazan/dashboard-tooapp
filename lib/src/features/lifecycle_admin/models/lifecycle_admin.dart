import '../../../core/utils/admin_amount.dart';

class LifecycleSettings {
  LifecycleSettings({required this.trialDays, this.maxSecondaryCategories});
  factory LifecycleSettings.fromJson(Map<String, Object?> json) =>
      LifecycleSettings(trialDays: json['trialDurationDays'] as int, maxSecondaryCategories: json['maxSecondaryCategories'] as int?);
  final int trialDays;
  final int? maxSecondaryCategories;
  Map<String, Object?> command(String id, String reason) => {
    'commandId': id,
    'trialDurationDays': trialDays,
    'reason': reason,
  };
}

class LifecyclePayment {
  LifecyclePayment.fromJson(Map<String, Object?> json)
    : id = json['id'] as String,
      providerId = json['providerProfileId'] as String,
      status = json['status'] as String,
      amountMinor = json['amountMinor'] as int,
      currency = json['currency'] as String,
      externalId = json['externalPaymentId'] as String?,
      requiresReview = json['requiresManualReview'] as bool;
  final String id, providerId, status, currency;
  final int amountMinor;
  final String? externalId;
  final bool requiresReview;
  String get formattedAmount => formatAdminMoneyMinor(amountMinor, currency);
}

class LifecyclePaymentPage {
  LifecyclePaymentPage.fromJson(Map<String, Object?> json)
    : items = (json['items'] as List)
          .map(
            (v) =>
                LifecyclePayment.fromJson(Map<String, Object?>.from(v as Map)),
          )
          .toList(),
      total = json['total'] as int;
  final List<LifecyclePayment> items;
  final int total;
}
