import 'package:flutter_test/flutter_test.dart';
import 'package:gloria_finance/features/member_experience/schedule/models/member_schedule_event.dart';

Map<String, dynamic> eventJson() => {
  'scheduleId': 'urn:schedule:11111111-1111-1111-1111-111111111111',
  'churchId': 'church-1',
  'type': 'SUNDAY_SERVICE',
  'title': 'Culto dominical',
  'description': 'Culto de adoración',
  'startsAt': '2026-12-13T14:00:00.000Z',
  'endsAt': '2026-12-13T16:00:00.000Z',
  'timezone': 'America/Sao_Paulo',
  'location': {'name': 'Templo Principal'},
  'director': {'memberId': 'member-1', 'name': 'Pr. Juan'},
  'preacher': {'memberId': 'member-2', 'name': 'Pr. Pedro'},
  'teams': [
    {
      'departmentId': 'dept-1',
      'departmentName': 'Alabanza',
      'participants': [
        {'memberId': 'member-3', 'name': 'Ana'},
        {'name': 'Invitado'},
      ],
    },
  ],
  'visibility': 'PUBLIC',
  'status': 'PUBLISHED',
  'createdAt': '2026-12-01T10:00:00.000Z',
  'createdByUserId': 'user-1',
  'updatedAt': '2026-12-02T10:00:00.000Z',
  'updatedByUserId': 'user-2',
};

void main() {
  group('MemberScheduleEvent', () {
    test('parses the current schedule contract', () {
      final event = MemberScheduleEvent.fromJson(eventJson());

      expect(event.scheduleId, startsWith('urn:schedule:'));
      expect(event.type, MemberScheduleType.sundayService);
      expect(event.title, 'Culto dominical');
      expect(event.description, 'Culto de adoración');
      expect(event.startsAt.toUtc(), DateTime.utc(2026, 12, 13, 14));
      expect(event.endsAt.toUtc(), DateTime.utc(2026, 12, 13, 16));
      expect(event.timezone, 'America/Sao_Paulo');
      expect(event.location.name, 'Templo Principal');
      expect(event.director.name, 'Pr. Juan');
      expect(event.preacher?.name, 'Pr. Pedro');
      expect(event.visibility, MemberScheduleVisibility.public);
      expect(event.status, MemberScheduleStatus.published);
      expect(event.hasTeams, isTrue);
      expect(event.teams.single.departmentName, 'Alabanza');
      expect(event.teams.single.participants, hasLength(2));
      expect(event.teams.single.participants.last.memberId, isNull);
    });

    test('accepts events without preacher, description or teams', () {
      final json =
          eventJson()
            ..remove('preacher')
            ..remove('description')
            ..['teams'] = <dynamic>[];

      final event = MemberScheduleEvent.fromJson(json);

      expect(event.preacher, isNull);
      expect(event.description, isNull);
      expect(event.teams, isEmpty);
      expect(event.hasTeams, isFalse);
    });

    test('maps every status and type value defined by the API', () {
      final statuses = {
        'DRAFT': MemberScheduleStatus.draft,
        'PUBLISHED': MemberScheduleStatus.published,
        'SUSPENDED': MemberScheduleStatus.suspended,
        'CANCELLED': MemberScheduleStatus.cancelled,
        'COMPLETED': MemberScheduleStatus.completed,
      };

      final types = {
        'SUNDAY_SERVICE': MemberScheduleType.sundayService,
        'BIBLE_STUDY': MemberScheduleType.bibleStudy,
        'YOUTH_MEETING': MemberScheduleType.youthMeeting,
        'WOMEN_MEETING': MemberScheduleType.womenMeeting,
        'MEN_MEETING': MemberScheduleType.menMeeting,
        'CHILDREN_MEETING': MemberScheduleType.childrenMeeting,
        'PRAYER_VIGIL': MemberScheduleType.prayerVigil,
        'REHEARSAL': MemberScheduleType.rehearsal,
        'CELL': MemberScheduleType.cell,
        'MINISTRY_MEETING': MemberScheduleType.ministryMeeting,
        'SPECIAL_EVENT': MemberScheduleType.specialEvent,
        'OTHER': MemberScheduleType.other,
      };

      statuses.forEach((raw, expected) {
        expect(MemberScheduleStatusX.fromApi(raw), expected);
      });

      types.forEach((raw, expected) {
        expect(MemberScheduleTypeX.fromApi(raw), expected);
      });
    });
  });
}
