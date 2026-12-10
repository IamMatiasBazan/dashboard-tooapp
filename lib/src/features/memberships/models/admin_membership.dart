class AdminMembershipTier {
  const AdminMembershipTier({
    required this.id,
    required this.name,
    required this.price,
    required this.isArchived,
    this.description,
    this.code,
  });
  final String id;
  final String name;
  final int price;
  final bool isArchived;
  final String? description;
  final String? code;

  factory AdminMembershipTier.fromJson(Map<String, Object?> json) =>
      AdminMembershipTier(
        id: json['id']! as String,
        name: json['name']! as String,
        price: json['price']! as int,
        isArchived: json['isArchived']! as bool,
        description: json['description'] as String?,
        code: json['code'] as String?,
      );
}

class AdminMembershipData {
  const AdminMembershipData({required this.tiers});
  final List<AdminMembershipTier> tiers;
}
