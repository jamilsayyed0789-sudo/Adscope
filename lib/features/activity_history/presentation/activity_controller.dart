import 'package:flutter/foundation.dart';

import '../../automations/domain/unified_automation_models.dart';
import '../data/activity_repository.dart';
import '../domain/activity_models.dart';

/// Manages Activity History search, channel/status/date filters, sorting,
/// and incremental pagination.
class ActivityController extends ChangeNotifier {
  ActivityController({
    ActivityRepository? repository,
    this.pageSize = 20,
  }) : _repository = repository ?? SampleActivityRepository();

  final ActivityRepository _repository;
  final int pageSize;

  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = false;
  int _currentPage = 0;
  int _loadEpoch = 0;
  List<ActivityRecord> _records = const [];
  String _searchQuery = '';
  UnifiedChannel? _channelFilter;
  ActivityExecutionStatus? _statusFilter;
  ActivityDateRange _dateRange = ActivityDateRange.allTime;
  ActivitySortOrder _sortOrder = ActivitySortOrder.newestFirst;

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  List<ActivityRecord> get allRecords => _records;
  String get searchQuery => _searchQuery;
  UnifiedChannel? get channelFilter => _channelFilter;
  ActivityExecutionStatus? get statusFilter => _statusFilter;
  ActivityDateRange get dateRange => _dateRange;
  ActivitySortOrder get sortOrder => _sortOrder;

  int get totalCount => _records.length;
  int get successCount => _records
      .where((r) => r.status == ActivityExecutionStatus.successful)
      .length;
  int get failedCount =>
      _records.where((r) => r.status == ActivityExecutionStatus.failed).length;
  int get pendingCount => _records
      .where((r) => r.status == ActivityExecutionStatus.pending)
      .length;

  List<ActivityRecord> get filteredRecords {
    final q = _searchQuery.trim().toLowerCase();
    final referenceDay = DateTime(2026, 12, 18);

    final list = _records.where((item) {
      if (_channelFilter != null && item.channel != _channelFilter) {
        return false;
      }
      if (_statusFilter != null && item.status != _statusFilter) {
        return false;
      }
      if (_dateRange == ActivityDateRange.today) {
        final isToday = item.timestamp.year == referenceDay.year &&
            item.timestamp.month == referenceDay.month &&
            item.timestamp.day == referenceDay.day;
        if (!isToday) return false;
      } else if (_dateRange == ActivityDateRange.last7Days) {
        final cutoff = referenceDay.subtract(const Duration(days: 7));
        if (item.timestamp.isBefore(cutoff)) return false;
      }
      if (q.isNotEmpty) {
        final matches = item.maskedCustomerNumber.toLowerCase().contains(q) ||
            item.ruleName.toLowerCase().contains(q) ||
            item.eventId.toLowerCase().contains(q);
        if (!matches) return false;
      }
      return true;
    }).toList();

    list.sort((a, b) {
      final cmp = a.timestamp.compareTo(b.timestamp);
      return _sortOrder == ActivitySortOrder.newestFirst ? -cmp : cmp;
    });
    return list;
  }

  Future<void> load() async {
    final epoch = ++_loadEpoch;
    _isLoading = true;
    _currentPage = 0;
    notifyListeners();

    final page = await _repository.fetchActivityPage(
      page: 0,
      pageSize: pageSize,
      channel: _channelFilter,
      status: _statusFilter,
      dateRange: _dateRange,
      searchQuery: _searchQuery,
      sortOrder: _sortOrder,
    );
    if (epoch != _loadEpoch) return;
    _records = List<ActivityRecord>.from(page.items);
    _hasMore = page.hasMore;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore) return;
    _isLoadingMore = true;
    notifyListeners();

    final nextPage = _currentPage + 1;
    final page = await _repository.fetchActivityPage(
      page: nextPage,
      pageSize: pageSize,
      channel: _channelFilter,
      status: _statusFilter,
      dateRange: _dateRange,
      searchQuery: _searchQuery,
      sortOrder: _sortOrder,
    );
    _records = [..._records, ...page.items];
    _currentPage = nextPage;
    _hasMore = page.hasMore;
    _isLoadingMore = false;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setChannelFilter(UnifiedChannel? channel) {
    _channelFilter = channel;
    notifyListeners();
  }

  void setStatusFilter(ActivityExecutionStatus? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setDateRange(ActivityDateRange range) {
    _dateRange = range;
    notifyListeners();
  }

  void setSortOrder(ActivitySortOrder order) {
    _sortOrder = order;
    notifyListeners();
  }

  ActivityRecord? findById(String eventId) {
    for (final item in _records) {
      if (item.eventId == eventId) return item;
    }
    return null;
  }
}
