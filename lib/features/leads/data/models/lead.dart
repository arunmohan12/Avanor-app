enum LeadStatus {
  newLead('new', 'New'),
  contacted('contacted', 'Contacted'),
  qualified('qualified', 'Qualified'),
  won('won', 'Won'),
  lost('lost', 'Lost');

  const LeadStatus(this.value, this.label);

  final String value;
  final String label;

  static LeadStatus fromValue(String? value) {
    return LeadStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => LeadStatus.newLead,
    );
  }
}

final class LeadRelatedEntity {
  const LeadRelatedEntity({required this.id, required this.name});

  final int id;
  final String name;

  factory LeadRelatedEntity.fromJson(Map<String, dynamic> json) {
    return LeadRelatedEntity(
      id: (json['id'] as num).toInt(),
      name: json['name']?.toString() ?? '',
    );
  }
}

final class Lead {
  const Lead({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.budget,
    required this.message,
    required this.source,
    required this.pageUrl,
    required this.developer,
    required this.property,
    required this.createdAt,
    required this.updatedAt,
    required this.status,
  });

  final int id;
  final String name;
  final String? phone;
  final String? email;
  final String? budget;
  final String? message;
  final String? source;
  final String? pageUrl;
  final LeadStatus status;
  final LeadRelatedEntity? developer;
  final LeadRelatedEntity? property;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Lead.fromJson(Map<String, dynamic> json) {
    return Lead(
      id: (json['id'] as num).toInt(),
      name: json['name']?.toString() ?? 'Unknown lead',
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
      budget: json['budget']?.toString(),
      message: json['message']?.toString(),
      source: json['source']?.toString(),
      status: LeadStatus.fromValue(json['status']?.toString()),
      pageUrl: json['page_url']?.toString(),
      developer: _parseRelatedEntity(json['developer']),
      property: _parseRelatedEntity(json['property']),
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
    );
  }

  static LeadRelatedEntity? _parseRelatedEntity(Object? value) {
    if (value is! Map) {
      return null;
    }

    return LeadRelatedEntity.fromJson(Map<String, dynamic>.from(value));
  }

  static DateTime? _parseDate(Object? value) {
    if (value == null) {
      return null;
    }

    return DateTime.tryParse(value.toString());
  }
}
