import 'package:flutter/widgets.dart';
import 'package:gloria_finance/features/member_experience/schedule/models/member_schedule_event.dart';
import 'package:intl/intl.dart';

String _localeTag(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

String formatScheduleDate(BuildContext context, DateTime instant) {
  return DateFormat(
    'EEEE, d MMMM',
    _localeTag(context),
  ).format(instant.toLocal());
}

String formatScheduleMonth(BuildContext context, DateTime instant) {
  return DateFormat(
    'MMM',
    _localeTag(context),
  ).format(instant.toLocal()).replaceAll('.', '').toUpperCase();
}

String formatScheduleTimeRange(
  BuildContext context,
  MemberScheduleEvent event,
) {
  final formatter = DateFormat.Hm(_localeTag(context));
  final start = event.startsAt.toLocal();
  final end = event.endsAt.toLocal();

  final startLabel = formatter.format(start);
  final endLabel = formatter.format(end);

  final crossesDay =
      start.year != end.year ||
      start.month != end.month ||
      start.day != end.day;

  if (!crossesDay) {
    return '$startLabel – $endLabel';
  }

  final endDateLabel = DateFormat.MMMd(_localeTag(context)).format(end);
  return '$startLabel – $endDateLabel $endLabel';
}
