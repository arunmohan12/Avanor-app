import '../../../../core/network/api_exception.dart';
import '../../../../core/storage/secure_storage.dart';
import '../models/lead.dart';
import '../models/lead_page.dart';
import '../services/lead_service.dart';

final class LeadRepository {
  LeadRepository(this._leadService, this._secureStorage);

  final LeadService _leadService;
  final SecureStorage _secureStorage;

  Future<LeadPage> getLeads({required int page}) async {
    final token = await _requireAccessToken();

    return _leadService.getLeads(token: token, page: page);
  }

  Future<Lead> getLead(int id) async {
    final token = await _requireAccessToken();

    return _leadService.getLead(token: token, id: id);
  }

  Future<String> _requireAccessToken() async {
    final token = await _secureStorage.readAccessToken();

    if (token == null || token.isEmpty) {
      throw const ApiException(
        message: 'Authentication is required.',
        statusCode: 401,
      );
    }

    return token;
  }

  Future<Lead> updateLead({
    required int id,
    required LeadStatus status,
    required String? message,
  }) async {
    final token = await _requireAccessToken();

    return _leadService.updateLead(
      token: token,
      id: id,
      status: status,
      message: message,
    );
  }
}
