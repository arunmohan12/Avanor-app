import 'package:flutter/foundation.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/models/lead.dart';
import '../../data/repositories/lead_repository.dart';

class LeadDetailViewModel extends ChangeNotifier {
  LeadDetailViewModel(this._repository);

  final LeadRepository _repository;

  Lead? _lead;
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;

  Lead? get lead => _lead;

  bool get isLoading => _isLoading;

  bool get isSaving => _isSaving;

  String? get errorMessage => _errorMessage;

  Future<void> load(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _lead = await _repository.getLead(id);
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (error, stackTrace) {
      debugPrint('Unable to load lead: $error');
      debugPrintStack(stackTrace: stackTrace);

      _errorMessage = 'Unable to load lead.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> save({
    required LeadStatus status,
    required String message,
  }) async {
    final currentLead = _lead;

    if (currentLead == null || _isSaving) {
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _lead = await _repository.updateLead(
        id: currentLead.id,
        status: status,
        message: message.trim().isEmpty ? null : message.trim(),
      );

      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (error, stackTrace) {
      debugPrint('Unable to update lead: $error');
      debugPrintStack(stackTrace: stackTrace);

      _errorMessage = 'Unable to save changes.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
