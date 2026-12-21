import 'package:flutter/foundation.dart';
import '../core/state/view_state.dart';
import '../data/repositories/hospital_repository.dart';
import '../models/hospital_model.dart';

/// Loads and manages Aswan hospitals and blood bank stock data.
class HospitalsProvider extends ChangeNotifier {
  final HospitalRepository _repository;

  List<HospitalModel> _hospitals = const [];
  ViewStatus _status = ViewStatus.loading;
  String? _errorMessage;

  HospitalsProvider(this._repository);

  List<HospitalModel> get hospitals => List.unmodifiable(_hospitals);
  ViewStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == ViewStatus.loading;
  bool get hasError => _status == ViewStatus.error;
  bool get isEmpty => _status == ViewStatus.empty;

  Future<void> reload() async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _hospitals = await _repository.getAllHospitals();
      _status = _hospitals.isEmpty ? ViewStatus.empty : ViewStatus.data;
    } catch (_) {
      _errorMessage = 'تعذر تحميل بيانات المستشفيات وبنوك الدم';
      _status = ViewStatus.error;
    }
    notifyListeners();
  }

  HospitalModel? getById(String id) {
    for (final hospital in _hospitals) {
      if (hospital.id == id) return hospital;
    }
    return null;
  }
}
