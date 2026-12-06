import 'package:dio/dio.dart';
import 'package:gloria_finance/core/app_http.dart';
import 'package:gloria_finance/features/auth/auth_persistence.dart';
import 'package:gloria_finance/features/member_experience/schedule/models/member_schedule_event.dart';

class MemberSchedulePage {
  final List<MemberScheduleEvent> events;
  final int count;
  final int? nextPage;

  const MemberSchedulePage({
    required this.events,
    required this.count,
    required this.nextPage,
  });
}

/// Lectura de la agenda para el miembro autenticado.
///
/// Solo consulta eventos `PUBLISHED` y `PUBLIC`: borradores, suspendidos y
/// cancelados no forman parte de lo que el miembro debe ver.
class MemberScheduleService extends AppHttp {
  static const int _maxPerPage = 100;

  Future<MemberSchedulePage> fetchUpcoming({
    int page = 1,
    int perPage = 20,
  }) async {
    final session = await AuthPersistence().restore();
    tokenAPI = session.token;

    // Desde el inicio del día local: así un evento en curso sigue visible.
    // El store descarta los que ya terminaron.
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);

    final queryParams = <String, dynamic>{
      'status': MemberScheduleStatus.published.name.toUpperCase(),
      'visibility': 'PUBLIC',
      'from': startOfDay.toUtc().toIso8601String(),
      'page': page,
      'perPage': perPage.clamp(1, _maxPerPage),
    };

    try {
      final response = await http.get(
        '${await getUrlApi()}schedule',
        queryParameters: queryParams,
        options: Options(headers: bearerToken()),
      );

      final data = response.data as Map<String, dynamic>;
      final results = data['results'] as List<dynamic>? ?? const [];
      final nextPag = data['nextPag'];

      return MemberSchedulePage(
        events: results
            .map(
              (json) =>
                  MemberScheduleEvent.fromJson(json as Map<String, dynamic>),
            )
            .toList(growable: false),
        count: data['count'] as int? ?? results.length,
        nextPage: nextPag is int ? nextPag : null,
      );
    } on DioException catch (e) {
      transformResponse(e.response?.data);
      rethrow;
    }
  }

  Future<MemberScheduleEvent> fetchById(String scheduleId) async {
    final session = await AuthPersistence().restore();
    tokenAPI = session.token;

    try {
      final response = await http.get(
        '${await getUrlApi()}schedule/$scheduleId',
        options: Options(headers: bearerToken()),
      );
      return MemberScheduleEvent.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      transformResponse(e.response?.data);
      rethrow;
    }
  }
}
