import '../models/lead.dart';
import '../models/lead_page.dart';

abstract interface class LeadService {
  Future<LeadPage> getLeads({required String token, required int page});

  Future<Lead> getLead({required String token, required int id});

  Future<Lead> updateLead({
    required String token,
    required int id,
    required LeadStatus status,
    required String? message,
  });
}
