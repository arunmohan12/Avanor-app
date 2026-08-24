import '../models/lead.dart';
import '../models/lead_page.dart';

abstract interface class LeadService {
  Future<LeadPage> getLeads({required String token, required int page});

  Future<Lead> getLead({required String token, required int id});
}
