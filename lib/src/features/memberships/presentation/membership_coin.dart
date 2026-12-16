import 'package:material_ui/material_ui.dart';

class MembershipCoin extends StatelessWidget {
  const MembershipCoin({super.key, this.code, this.size = 32});

  final String? code;
  final double size;

  @override
  Widget build(BuildContext context) {
    final asset = switch (code?.toUpperCase()) {
      'GOLD' => 'assets/coin-gold-too.png',
      'SILVER' => 'assets/coin-silver-too.png',
      _ => null,
    };
    if (asset == null) return Icon(Icons.card_membership_outlined, size: size);
    return Image.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      semanticLabel: 'Membresía ${code?.toLowerCase()}',
    );
  }
}
