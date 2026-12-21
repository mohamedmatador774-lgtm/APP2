import 'package:flutter/foundation.dart';
import '../core/state/view_state.dart';
import '../data/repositories/user_repository.dart';
import '../models/user_model.dart';

/// Executes real queries for available donors by blood type, city, and area.
class DonorsSearchProvider extends ChangeNotifier {
  final UserRepository _userRepository;

  List<UserModel> _donors = const [];
  List<UserModel> _allDonors = const [];
  ViewStatus _status = ViewStatus.loading;
  String? _errorMessage;

  String _lastBloodType = 'O-';
  String _lastCity = 'أسوان';
  String _lastArea = 'كل المناطق';

  DonorsSearchProvider(this._userRepository);

  List<UserModel> get donors => List.unmodifiable(_donors);
  List<UserModel> get allDonors => List.unmodifiable(_allDonors);
  int get totalRegisteredDonors => _allDonors.length;
  int get coveredAreasCount =>
      _allDonors.map((d) => d.area.isEmpty ? d.city : d.area).toSet().length;

  ViewStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == ViewStatus.loading;
  bool get hasError => _status == ViewStatus.error;
  bool get isEmpty => _status == ViewStatus.empty;

  Future<void> reload() {
    return search(
      bloodType: _lastBloodType,
      city: _lastCity,
      area: _lastArea,
    );
  }

  Future<void> search({
    required String bloodType,
    required String city,
    required String area,
  }) async {
    _lastBloodType = bloodType;
    _lastCity = city;
    _lastArea = area;
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final all = await _userRepository.getAllUsers();
      _allDonors = all.where((u) => u.role == 'donor').toList();
      _donors = await _userRepository.getAvailableDonors(
        bloodType: bloodType,
        city: city,
        area: area,
      );
      _status = _donors.isEmpty ? ViewStatus.empty : ViewStatus.data;
    } catch (_) {
      _errorMessage = 'تعذر البحث عن المتبرعين، يرجى المحاولة مرة أخرى';
      _status = ViewStatus.error;
    }
    notifyListeners();
  }
}
