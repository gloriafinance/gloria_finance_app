// Contrato de lectura de eventos para la experiencia del miembro.
// Mapea 1:1 con GET /api/v1/schedule del backend actual:
// sin recurrencia, sin scheduleItemId y con estados DRAFT..COMPLETED.

enum MemberScheduleType {
  sundayService,
  bibleStudy,
  youthMeeting,
  womenMeeting,
  menMeeting,
  childrenMeeting,
  prayerVigil,
  rehearsal,
  cell,
  ministryMeeting,
  specialEvent,
  other,
}

extension MemberScheduleTypeX on MemberScheduleType {
  String get apiValue {
    switch (this) {
      case MemberScheduleType.sundayService:
        return 'SUNDAY_SERVICE';
      case MemberScheduleType.bibleStudy:
        return 'BIBLE_STUDY';
      case MemberScheduleType.youthMeeting:
        return 'YOUTH_MEETING';
      case MemberScheduleType.womenMeeting:
        return 'WOMEN_MEETING';
      case MemberScheduleType.menMeeting:
        return 'MEN_MEETING';
      case MemberScheduleType.childrenMeeting:
        return 'CHILDREN_MEETING';
      case MemberScheduleType.prayerVigil:
        return 'PRAYER_VIGIL';
      case MemberScheduleType.rehearsal:
        return 'REHEARSAL';
      case MemberScheduleType.cell:
        return 'CELL';
      case MemberScheduleType.ministryMeeting:
        return 'MINISTRY_MEETING';
      case MemberScheduleType.specialEvent:
        return 'SPECIAL_EVENT';
      case MemberScheduleType.other:
        return 'OTHER';
    }
  }

  String get labelKey {
    switch (this) {
      case MemberScheduleType.sundayService:
        return 'schedule_type_sunday_service';
      case MemberScheduleType.bibleStudy:
        return 'schedule_type_bible_study';
      case MemberScheduleType.youthMeeting:
        return 'schedule_type_youth_meeting';
      case MemberScheduleType.womenMeeting:
        return 'schedule_type_women_meeting';
      case MemberScheduleType.menMeeting:
        return 'schedule_type_men_meeting';
      case MemberScheduleType.childrenMeeting:
        return 'schedule_type_children_meeting';
      case MemberScheduleType.prayerVigil:
        return 'schedule_type_prayer_vigil';
      case MemberScheduleType.rehearsal:
        return 'schedule_type_rehearsal';
      case MemberScheduleType.cell:
        return 'schedule_type_cell';
      case MemberScheduleType.ministryMeeting:
        return 'schedule_type_ministry_meeting';
      case MemberScheduleType.specialEvent:
        return 'schedule_type_special_event';
      case MemberScheduleType.other:
        return 'schedule_type_other';
    }
  }

  static MemberScheduleType fromApi(String value) {
    return MemberScheduleType.values.firstWhere(
      (type) => type.apiValue == value,
      orElse: () => MemberScheduleType.other,
    );
  }
}

enum MemberScheduleStatus { draft, published, suspended, cancelled, completed }

extension MemberScheduleStatusX on MemberScheduleStatus {
  String get labelKey {
    switch (this) {
      case MemberScheduleStatus.draft:
        return 'schedule_status_draft';
      case MemberScheduleStatus.published:
        return 'schedule_status_published';
      case MemberScheduleStatus.suspended:
        return 'schedule_status_suspended';
      case MemberScheduleStatus.cancelled:
        return 'schedule_status_cancelled';
      case MemberScheduleStatus.completed:
        return 'schedule_status_completed';
    }
  }

  static MemberScheduleStatus fromApi(String value) {
    return MemberScheduleStatus.values.firstWhere(
      (status) => status.name.toUpperCase() == value,
      orElse: () => MemberScheduleStatus.draft,
    );
  }
}

enum MemberScheduleVisibility { public, internalLeaders }

extension MemberScheduleVisibilityX on MemberScheduleVisibility {
  String get labelKey {
    switch (this) {
      case MemberScheduleVisibility.public:
        return 'schedule_visibility_public';
      case MemberScheduleVisibility.internalLeaders:
        return 'schedule_visibility_internal_leaders';
    }
  }

  static MemberScheduleVisibility fromApi(String value) {
    switch (value) {
      case 'INTERNAL_LEADERS':
        return MemberScheduleVisibility.internalLeaders;
      default:
        return MemberScheduleVisibility.public;
    }
  }
}

class MemberScheduleLocation {
  final String name;

  const MemberScheduleLocation({required this.name});

  factory MemberScheduleLocation.fromJson(Map<String, dynamic> json) {
    return MemberScheduleLocation(name: json['name'] as String);
  }
}

class MemberSchedulePerson {
  final String? memberId;
  final String name;

  const MemberSchedulePerson({this.memberId, required this.name});

  factory MemberSchedulePerson.fromJson(Map<String, dynamic> json) {
    return MemberSchedulePerson(
      memberId: json['memberId'] as String?,
      name: json['name'] as String,
    );
  }
}

class MemberScheduleTeam {
  final String departmentId;
  final String departmentName;
  final List<MemberSchedulePerson> participants;

  const MemberScheduleTeam({
    required this.departmentId,
    required this.departmentName,
    required this.participants,
  });

  factory MemberScheduleTeam.fromJson(Map<String, dynamic> json) {
    final rawParticipants = json['participants'] as List<dynamic>? ?? const [];

    return MemberScheduleTeam(
      departmentId: json['departmentId'] as String,
      departmentName: json['departmentName'] as String,
      participants: rawParticipants
          .map(
            (participant) => MemberSchedulePerson.fromJson(
              participant as Map<String, dynamic>,
            ),
          )
          .toList(growable: false),
    );
  }
}

class MemberScheduleEvent {
  final String scheduleId;
  final String churchId;
  final MemberScheduleType type;
  final String title;
  final String? description;
  final DateTime startsAt;
  final DateTime endsAt;
  final String timezone;
  final MemberScheduleLocation location;
  final MemberSchedulePerson director;
  final MemberSchedulePerson? preacher;
  final List<MemberScheduleTeam> teams;
  final MemberScheduleVisibility visibility;
  final MemberScheduleStatus status;
  final DateTime createdAt;
  final String createdByUserId;
  final DateTime? updatedAt;
  final String? updatedByUserId;

  const MemberScheduleEvent({
    required this.scheduleId,
    required this.churchId,
    required this.type,
    required this.title,
    this.description,
    required this.startsAt,
    required this.endsAt,
    required this.timezone,
    required this.location,
    required this.director,
    this.preacher,
    required this.teams,
    required this.visibility,
    required this.status,
    required this.createdAt,
    required this.createdByUserId,
    this.updatedAt,
    this.updatedByUserId,
  });

  factory MemberScheduleEvent.fromJson(Map<String, dynamic> json) {
    final rawPreacher = json['preacher'];
    final rawTeams = json['teams'] as List<dynamic>? ?? const [];
    final rawUpdatedAt = json['updatedAt'] as String?;

    return MemberScheduleEvent(
      scheduleId: json['scheduleId'] as String,
      churchId: json['churchId'] as String,
      type: MemberScheduleTypeX.fromApi(json['type'] as String),
      title: json['title'] as String,
      description: json['description'] as String?,
      startsAt: DateTime.parse(json['startsAt'] as String),
      endsAt: DateTime.parse(json['endsAt'] as String),
      timezone: json['timezone'] as String,
      location: MemberScheduleLocation.fromJson(
        json['location'] as Map<String, dynamic>,
      ),
      director: MemberSchedulePerson.fromJson(
        json['director'] as Map<String, dynamic>,
      ),
      preacher:
          rawPreacher is Map<String, dynamic>
              ? MemberSchedulePerson.fromJson(rawPreacher)
              : null,
      teams: rawTeams
          .map(
            (team) => MemberScheduleTeam.fromJson(team as Map<String, dynamic>),
          )
          .toList(growable: false),
      visibility: MemberScheduleVisibilityX.fromApi(
        json['visibility'] as String,
      ),
      status: MemberScheduleStatusX.fromApi(json['status'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      createdByUserId: json['createdByUserId'] as String,
      updatedAt:
          rawUpdatedAt == null || rawUpdatedAt.isEmpty
              ? null
              : DateTime.parse(rawUpdatedAt),
      updatedByUserId: json['updatedByUserId'] as String?,
    );
  }

  bool get hasTeams => teams.any((team) => team.participants.isNotEmpty);
}
