import 'package:flutter/foundation.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/models/lead.dart';
import '../../data/repositories/lead_repository.dart';

class LeadListViewModel extends ChangeNotifier {
  LeadListViewModel(this._leadRepository);

  final LeadRepository _leadRepository;

  final List<Lead> _leads = [];

  bool _isLoading = false;
  bool _isLoadingMore = false;

  String? _errorMessage;

  int _currentPage = 0;
  int _lastPage = 1;

  List<Lead> get leads => List.unmodifiable(_leads);

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;

  String? get errorMessage => _errorMessage;

  bool get hasMore => _currentPage < _lastPage;

  Future<void> loadInitial() async {
    if (_isLoading) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final page = await _leadRepository.getLeads(page: 1);

      _leads
        ..clear()
        ..addAll(page.leads);

      _currentPage = page.currentPage;
      _lastPage = page.lastPage;
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (error, stackTrace) {
      debugPrint('Lead loading failed: $error');
      debugPrintStack(stackTrace: stackTrace);

      _errorMessage = 'Unable to load leads.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() {
    return loadInitial();
  }

  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || !hasMore) {
      return;
    }

    _isLoadingMore = true;
    notifyListeners();

    try {
      final page = await _leadRepository.getLeads(page: _currentPage + 1);

      _leads.addAll(page.leads);

      _currentPage = page.currentPage;
      _lastPage = page.lastPage;
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (error, stackTrace) {
      debugPrint('More leads loading failed: $error');
      debugPrintStack(stackTrace: stackTrace);

      _errorMessage = 'Unable to load more leads.';
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }
}
