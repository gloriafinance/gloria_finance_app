import 'package:flutter/foundation.dart';
import 'package:gloria_finance/features/member_experience/schedule/models/member_schedule_event.dart';
import 'package:gloria_finance/features/member_experience/schedule/service/member_schedule_service.dart';

class MemberScheduleStore extends ChangeNotifier {
  final MemberScheduleService _service;

  MemberScheduleStore({MemberScheduleService? service})
    : _service = service ?? MemberScheduleService();

  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasError = false;
  List<MemberScheduleEvent> events = const [];

  int? _nextPage;

  Future<void> load() async {
    isLoading = true;
    hasError = false;
    notifyListeners();

    try {
      final page = await _service.fetchUpcoming();
      events = _upcomingOnly(page.events);
      _nextPage = page.nextPage;
    } catch (_) {
      hasError = true;
      events = const [];
      _nextPage = null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Un evento sigue vigente mientras no haya terminado, aunque ya haya
  /// empezado.
  List<MemberScheduleEvent> _upcomingOnly(List<MemberScheduleEvent> page) {
    final now = DateTime.now();
    return page.where((event) => event.endsAt.isAfter(now)).toList()
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
  }

  Future<void> loadMore() async {
    final nextPage = _nextPage;
    if (nextPage == null || isLoading || isLoadingMore) {
      return;
    }

    isLoadingMore = true;
    notifyListeners();

    try {
      final page = await _service.fetchUpcoming(page: nextPage);
      events = [...events, ..._upcomingOnly(page.events)];
      _nextPage = page.nextPage;
      hasError = false;
    } catch (_) {
      hasError = true;
    } finally {
      isLoadingMore = false;
      notifyListeners();
    }
  }
}
