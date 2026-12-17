import 'dart:convert';

class BrandSettings {
  const BrandSettings({
    required this.businessName,
    required this.tagline,
    required this.ownerName,
    required this.phone,
    required this.email,
    required this.website,
    required this.address,
    required this.taxId,
    required this.bankDetails,
    required this.defaultTaxRate,
    required this.termsAndConditions,
    this.logoPath,
  });

  final String businessName;
  final String tagline;
  final String ownerName;
  final String phone;
  final String email;
  final String website;
  final String address;
  final String taxId;
  final String bankDetails;
  final double defaultTaxRate;
  final String termsAndConditions;
  final String? logoPath;

  factory BrandSettings.defaults() {
    return const BrandSettings(
      businessName: 'MUDI · Mundo Digital',
      tagline: 'Tecnología que responde.',
      ownerName: 'Francisco Hernández',
      phone: '+52 220 140 0674',
      email: 'hola@mudi.mx',
      website: 'mudi.mx',
      address: 'Oaxaca de Juárez, Oaxaca, México',
      taxId: '',
      bankDetails: '',
      defaultTaxRate: 16.0,
      termsAndConditions:
          '• Cotización válida por 15 días naturales.\n'
          '• Anticipo del 50 % para iniciar desarrollo o servicio.\n'
          '• Plazos de entrega confirmados por escrito al aprobar.',
    );
  }

  BrandSettings copyWith({
    String? businessName,
    String? tagline,
    String? ownerName,
    String? phone,
    String? email,
    String? website,
    String? address,
    String? taxId,
    String? bankDetails,
    double? defaultTaxRate,
    String? termsAndConditions,
    String? logoPath,
  }) {
    return BrandSettings(
      businessName: businessName ?? this.businessName,
      tagline: tagline ?? this.tagline,
      ownerName: ownerName ?? this.ownerName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      website: website ?? this.website,
      address: address ?? this.address,
      taxId: taxId ?? this.taxId,
      bankDetails: bankDetails ?? this.bankDetails,
      defaultTaxRate: defaultTaxRate ?? this.defaultTaxRate,
      termsAndConditions: termsAndConditions ?? this.termsAndConditions,
      logoPath: logoPath ?? this.logoPath,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'businessName': businessName,
      'tagline': tagline,
      'ownerName': ownerName,
      'phone': phone,
      'email': email,
      'website': website,
      'address': address,
      'taxId': taxId,
      'bankDetails': bankDetails,
      'defaultTaxRate': defaultTaxRate,
      'termsAndConditions': termsAndConditions,
      'logoPath': logoPath,
    };
  }

  factory BrandSettings.fromMap(Map<String, dynamic> map) {
    return BrandSettings(
      businessName: map['businessName'] as String? ?? 'MUDI · Mundo Digital',
      tagline: map['tagline'] as String? ?? 'Tecnología que responde.',
      ownerName: map['ownerName'] as String? ?? 'Francisco Hernández',
      phone: map['phone'] as String? ?? '+52 220 140 0674',
      email: map['email'] as String? ?? 'hola@mudi.mx',
      website: map['website'] as String? ?? 'mudi.mx',
      address: map['address'] as String? ?? 'Oaxaca de Juárez, Oaxaca',
      taxId: map['taxId'] as String? ?? '',
      bankDetails: map['bankDetails'] as String? ?? '',
      defaultTaxRate: (map['defaultTaxRate'] as num?)?.toDouble() ?? 16.0,
      termsAndConditions: map['termsAndConditions'] as String? ?? '',
      logoPath: map['logoPath'] as String?,
    );
  }

  String toJson() => jsonEncode(toMap());

  factory BrandSettings.fromJson(String source) =>
      BrandSettings.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
