import 'dart:convert';

enum TicketStatus {
  borrador('Borrador'),
  cotizado('Cotizado'),
  aprobado('Aprobado'),
  enProceso('En proceso'),
  cerrado('Cerrado');

  const TicketStatus(this.label);
  final String label;

  static TicketStatus fromName(String value) {
    return TicketStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TicketStatus.borrador,
    );
  }
}

class TicketItem {
  const TicketItem({
    required this.id,
    required this.description,
    required this.quantity,
    required this.unitPrice,
    this.discount = 0,
  });

  final String id;
  final String description;
  final double quantity;
  final double unitPrice;
  final double discount;

  double get lineTotal {
    final raw = (quantity * unitPrice) - discount;
    return raw < 0 ? 0 : raw;
  }

  TicketItem copyWith({
    String? id,
    String? description,
    double? quantity,
    double? unitPrice,
    double? discount,
  }) {
    return TicketItem(
      id: id ?? this.id,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      discount: discount ?? this.discount,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'description': description,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'discount': discount,
    };
  }

  factory TicketItem.fromMap(Map<String, dynamic> map) {
    return TicketItem(
      id: map['id'] as String,
      description: map['description'] as String? ?? '',
      quantity: (map['quantity'] as num?)?.toDouble() ?? 1,
      unitPrice: (map['unitPrice'] as num?)?.toDouble() ?? 0,
      discount: (map['discount'] as num?)?.toDouble() ?? 0,
    );
  }
}

class Ticket {
  const Ticket({
    required this.id,
    required this.folio,
    required this.status,
    required this.clientName,
    required this.clientPhone,
    required this.clientEmail,
    required this.issueDate,
    required this.validUntil,
    required this.items,
    required this.taxRate,
    required this.includeTax,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = 'pending',
  });

  final String id;
  final String folio;
  final TicketStatus status;
  final String clientName;
  final String clientPhone;
  final String clientEmail;
  final DateTime issueDate;
  final DateTime validUntil;
  final List<TicketItem> items;
  final double taxRate;
  final bool includeTax;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String syncStatus;

  double get subtotal =>
      items.fold(0, (sum, item) => sum + item.lineTotal);

  double get taxTotal => includeTax ? subtotal * (taxRate / 100) : 0;

  double get total => subtotal + taxTotal;

  Ticket copyWith({
    String? id,
    String? folio,
    TicketStatus? status,
    String? clientName,
    String? clientPhone,
    String? clientEmail,
    DateTime? issueDate,
    DateTime? validUntil,
    List<TicketItem>? items,
    double? taxRate,
    bool? includeTax,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? syncStatus,
  }) {
    return Ticket(
      id: id ?? this.id,
      folio: folio ?? this.folio,
      status: status ?? this.status,
      clientName: clientName ?? this.clientName,
      clientPhone: clientPhone ?? this.clientPhone,
      clientEmail: clientEmail ?? this.clientEmail,
      issueDate: issueDate ?? this.issueDate,
      validUntil: validUntil ?? this.validUntil,
      items: items ?? this.items,
      taxRate: taxRate ?? this.taxRate,
      includeTax: includeTax ?? this.includeTax,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'folio': folio,
      'status': status.name,
      'clientName': clientName,
      'clientPhone': clientPhone,
      'clientEmail': clientEmail,
      'issueDate': issueDate.toIso8601String(),
      'validUntil': validUntil.toIso8601String(),
      'items': items.map((e) => e.toMap()).toList(),
      'taxRate': taxRate,
      'includeTax': includeTax,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'syncStatus': syncStatus,
    };
  }

  factory Ticket.fromMap(Map<String, dynamic> map) {
    return Ticket(
      id: map['id'] as String,
      folio: map['folio'] as String,
      status: TicketStatus.fromName(map['status'] as String? ?? 'borrador'),
      clientName: map['clientName'] as String? ?? '',
      clientPhone: map['clientPhone'] as String? ?? '',
      clientEmail: map['clientEmail'] as String? ?? '',
      issueDate: DateTime.parse(map['issueDate'] as String),
      validUntil: DateTime.parse(map['validUntil'] as String),
      items: (map['items'] as List<dynamic>? ?? [])
          .map((e) => TicketItem.fromMap(e as Map<String, dynamic>))
          .toList(),
      taxRate: (map['taxRate'] as num?)?.toDouble() ?? 16.0,
      includeTax: map['includeTax'] as bool? ?? true,
      notes: map['notes'] as String? ?? '',
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      syncStatus: map['syncStatus'] as String? ?? 'pending',
    );
  }

  String toJson() => jsonEncode(toMap());

  factory Ticket.fromJson(String source) =>
      Ticket.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
