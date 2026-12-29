import 'package:flutter/foundation.dart';

import '../data/dashboard_repository.dart';
import '../domain/dashboard_models.dart';

enum DashboardViewState { loading, loaded, empty, error }

/// Manages dashboard loading, empty, error, and channel toggle states.
class DashboardController extends ChangeNotifier {
  DashboardController({
    DashboardRepository? repository,
    this.userName = 'Adsscope User',
    this.businessName = 'My Business',
  }) : _repository = repository ?? SampleDashboardRepository();

  final DashboardRepository _repository;
  final String userName;
  final String businessName;

  DashboardViewState _state = DashboardViewState.loading;
  DashboardData? _data;
  String? _errorMessage;

  DashboardViewState get state => _state;
  DashboardData? get data => _data;
  String? get errorMessage => _errorMessage;

  Future<void> loadDashboard({
    bool simulateEmpty = false,
    bool simulateError = false,
  }) async {
    _state = DashboardViewState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repository.fetchDashboard(
        userName: userName,
        businessName: businessName,
        simulateEmpty: simulateEmpty,
        simulateError: simulateError,
      );

      if (result == null) {
        _data = null;
        _state = DashboardViewState.empty;
      } else {
        _data = result;
        _state = DashboardViewState.loaded;
      }
    } catch (_) {
      _data = null;
      _errorMessage = 'Could not load dashboard metrics. Please try again.';
      _state = DashboardViewState.error;
    }
    notifyListeners();
  }

  void toggleChannel(AutomationChannelType channel, bool enabled) {
    final current = _data;
    if (current == null) return;

    final updated = current.channels.map((item) {
      if (item.channel != channel) return item;
      final status = switch (channel) {
        AutomationChannelType.whatsapp => enabled ? 'Connected' : 'Paused',
        _ => enabled ? 'Active' : 'Paused',
      };
      return item.copyWith(isActive: enabled, statusLabel: status);
    }).toList();

    _data = current.copyWith(channels: updated);
    notifyListeners();
  }
}
