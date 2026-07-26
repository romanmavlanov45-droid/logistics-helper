class CargoOrder {
  const CargoOrder({
    required this.id,
    required this.status,
    required this.loadingAddress,
    required this.loadingLat,
    required this.loadingLng,
    required this.unloadingAddress,
    required this.unloadingLat,
    required this.unloadingLng,
    required this.weightKg,
    required this.bodyType,
    required this.price,
    this.currency = 'RUB',
    this.volumeM3,
    this.description,
    this.loadingDate,
    this.escrowStatus,
    this.paymentUrl,
    this.holdId,
    this.paymentHoldStatus,
    this.driverId,
    this.customerId,
  });

  final String id;
  final String status;
  final String loadingAddress;
  final double loadingLat;
  final double loadingLng;
  final String unloadingAddress;
  final double unloadingLat;
  final double unloadingLng;
  final double weightKg;
  final double? volumeM3;
  final String bodyType;
  final double price;
  final String currency;
  final String? description;
  final String? loadingDate;
  final String? escrowStatus;
  final String? paymentUrl;
  final String? holdId;
  final String? paymentHoldStatus;
  final String? driverId;
  final String? customerId;

  bool get needsPayment =>
      paymentUrl != null &&
      paymentUrl!.isNotEmpty &&
      (paymentHoldStatus == 'pending' || escrowStatus == 'pending');

  factory CargoOrder.fromJson(Map<String, dynamic> json) {
    final loadingAddr =
        json['loadingAddress'] as String? ?? json['from'] as String? ?? '';
    final unloadingAddr =
        json['unloadingAddress'] as String? ?? json['to'] as String? ?? '';
    final weight = json['weightKg'] ?? json['weight'];

    return CargoOrder(
      id: json['id'] as String,
      status: json['status'] as String? ?? 'published',
      loadingAddress: loadingAddr,
      loadingLat: (json['loadingLat'] as num?)?.toDouble() ?? 0,
      loadingLng: (json['loadingLng'] as num?)?.toDouble() ?? 0,
      unloadingAddress: unloadingAddr,
      unloadingLat: (json['unloadingLat'] as num?)?.toDouble() ?? 0,
      unloadingLng: (json['unloadingLng'] as num?)?.toDouble() ?? 0,
      weightKg: (weight as num?)?.toDouble() ?? 0,
      volumeM3: (json['volumeM3'] as num?)?.toDouble(),
      bodyType: json['bodyType'] as String? ?? json['cargoType'] as String? ?? 'tent',
      price: (json['price'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'RUB',
      description: json['description'] as String?,
      loadingDate: json['loadingDate']?.toString() ?? json['pickupDate']?.toString(),
      escrowStatus: json['escrowStatus'] as String?,
      paymentUrl: json['paymentUrl'] as String?,
      holdId: json['holdId'] as String?,
      paymentHoldStatus: json['paymentHoldStatus'] as String? ??
          json['holdStatus'] as String? ??
          json['escrowStatus'] as String?,
      driverId: json['driverId'] as String?,
      customerId: json['customerId'] as String? ?? json['createdBy'] as String?,
    );
  }
}
