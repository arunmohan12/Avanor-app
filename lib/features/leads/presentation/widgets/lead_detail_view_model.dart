// import 'package:flutter/foundation.dart';
//
// import '../../../../core/network/api_exception.dart';
// import '../../data/models/lead.dart';
// import '../../data/repositories/lead_repository.dart';
//
// class LeadDetailViewModel extends ChangeNotifier {
//   LeadDetailViewModel(this._leadRepository);
//
//   final LeadRepository _leadRepository;
//
//   Lead? _lead;
//   bool _isLoading = false;
//   String? _errorMessage;
//
//   Lead? get lead => _lead;
//   bool get isLoading => _isLoading;
//   String? get errorMessage => _errorMessage;
//
//   Future<void> load(int id) async {
//     _isLoading = true;
//     _errorMessage = null;
//     notifyListeners();
//
//     try {
//       _lead = await _leadRepository.getLead(id);
//     } on ApiException catch (error) {
//       _errorMessage = error.message;
//     } catch (error, stackTrace) {
//       debugPrint('Lead detail loading failed: $error');
//       debugPrintStack(stackTrace: stackTrace);
//
//       _errorMessage = 'Unable to load lead details.';
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
// }
