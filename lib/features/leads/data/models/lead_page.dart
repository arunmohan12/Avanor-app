import 'lead.dart';

final class LeadPage {
  const LeadPage({
    required this.leads,
    required this.currentPage,
    required this.lastPage,
  });

  final List<Lead> leads;
  final int currentPage;
  final int lastPage;

  bool get hasMore => currentPage < lastPage;

  factory LeadPage.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];

    final leads = rawData is List
        ? rawData
              .whereType<Map>()
              .map((item) => Lead.fromJson(Map<String, dynamic>.from(item)))
              .toList()
        : <Lead>[];

    final rawMeta = json['meta'];

    final meta = rawMeta is Map
        ? Map<String, dynamic>.from(rawMeta)
        : <String, dynamic>{};

    return LeadPage(
      leads: leads,
      currentPage: (meta['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (meta['last_page'] as num?)?.toInt() ?? 1,
    );
  }
}
