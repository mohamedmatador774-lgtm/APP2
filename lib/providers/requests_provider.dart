import 'package:flutter/foundation.dart';
import '../core/state/view_state.dart';
import '../data/repositories/blood_request_repository.dart';
import '../models/blood_request_model.dart';

/// Loads and creates blood donation requests with derived collection counts.
class RequestsProvider extends ChangeNotifier {
  final BloodRequestRepository _repository;

  List<BloodRequestModel> _requests = const [];
  ViewStatus _status = ViewStatus.loading;
  String? _errorMessage;
  bool _isSubmitting = false;

  RequestsProvider(this._repository);

  List<BloodRequestModel> get allRequests => List.unmodifiable(_requests);
  List<BloodRequestModel> get activeRequests =>
      _requests.where((r) => r.status == 'active').toList(growable: false);
  List<BloodRequestModel> get pendingRequests =>
      _requests.where((r) => r.status == 'pending').toList(growable: false);

  ViewStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == ViewStatus.loading;
  bool get hasError => _status == ViewStatus.error;
  bool get isEmpty => _status == ViewStatus.empty;
  bool get isSubmitting => _isSubmitting;

  Future<void> reload() async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _requests = await _repository.getAllRequests();
      _status = activeRequests.isEmpty ? ViewStatus.empty : ViewStatus.data;
    } catch (_) {
      _errorMessage = 'تعذر تحميل طلبات الاستغاثة، يرجى المحاولة مرة أخرى';
      _status = ViewStatus.error;
    }
    notifyListeners();
  }

  BloodRequestModel? getById(String id) {
    for (final req in _requests) {
      if (req.id == id) return req;
    }
    return null;
  }

  Future<BloodRequestModel?> fetchById(String id) async {
    try {
      return await _repository.getRequestById(id);
    } catch (_) {
      return null;
    }
  }

  Future<bool> createRequest(BloodRequestModel request) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.createRequest(request);
      _requests = await _repository.getAllRequests();
      _status = activeRequests.isEmpty ? ViewStatus.empty : ViewStatus.data;
      _isSubmitting = false;
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'تعذر حفظ طلب الاستغاثة، يرجى المحاولة مرة أخرى';
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }
}
