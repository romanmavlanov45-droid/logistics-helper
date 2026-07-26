class UserModel {
  const UserModel({
    required this.id,
    required this.phone,
    this.fullName,
    this.photoUrl,
    this.balance = 0,
    this.professionalRating = 5,
    this.humanRating = 5,
    this.referralCode,
    this.subscriptionTier = 'BASIC',
    this.language = 'ru',
    this.adsDisabled = false,
  });

  final String id;
  final String phone;
  final String? fullName;
  final String? photoUrl;
  final double balance;
  final double professionalRating;
  final double humanRating;
  final String? referralCode;
  final String subscriptionTier;
  final String language;
  final bool adsDisabled;

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        phone: json['phone'] as String,
        fullName: json['fullName'] as String?,
        photoUrl: json['photoUrl'] as String?,
        balance: (json['balance'] as num?)?.toDouble() ?? 0,
        professionalRating:
            (json['professionalRating'] as num?)?.toDouble() ?? 5,
        humanRating: (json['humanRating'] as num?)?.toDouble() ?? 5,
        referralCode: json['referralCode'] as String?,
        subscriptionTier: json['subscriptionTier'] as String? ?? 'BASIC',
        language: json['language'] as String? ?? 'ru',
        adsDisabled: json['adsDisabled'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'language': language,
      };
}
