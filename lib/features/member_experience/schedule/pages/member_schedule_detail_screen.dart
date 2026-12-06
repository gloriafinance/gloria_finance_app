import 'package:gloria_finance/core/theme/app_color.dart';
import 'package:gloria_finance/core/theme/app_fonts.dart';
import 'package:gloria_finance/core/utils/app_localizations_ext.dart';
import 'package:gloria_finance/features/member_experience/schedule/models/member_schedule_event.dart';
import 'package:gloria_finance/features/member_experience/schedule/utils/member_schedule_formatters.dart';
import 'package:gloria_finance/features/member_experience/widgets/member_header.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MemberScheduleDetailScreen extends StatelessWidget {
  final MemberScheduleEvent event;

  const MemberScheduleDetailScreen({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasDetails =
        _hasText(event.description) ||
        event.director.name.trim().isNotEmpty ||
        (event.preacher?.name.trim().isNotEmpty ?? false) ||
        event.hasTeams;

    return Column(
      children: [
        MemberHeaderWidget(
          title: l10n.schedule_list_title,
          onBack: () => context.pop(),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            children: [
              _HeroEventCard(event: event),
              const SizedBox(height: 14),
              _SectionCard(
                title: l10n.member_schedule_detail_information_title,
                child: _InformationBody(event: event),
              ),
              const SizedBox(height: 14),
              _SectionCard(
                title: l10n.member_schedule_detail_details_title,
                trailing:
                    hasDetails
                        ? null
                        : Text(
                          l10n.member_schedule_detail_optional_label,
                          style: TextStyle(
                            fontFamily: AppFonts.fontText,
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                child: _DetailsBody(event: event),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

bool _hasText(String? value) => value != null && value.trim().isNotEmpty;

class _HeroEventCard extends StatelessWidget {
  final MemberScheduleEvent event;

  const _HeroEventCard({required this.event});

  @override
  Widget build(BuildContext context) {
    final dateLabel = formatScheduleDate(context, event.startsAt);

    return _GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            event.title,
            style: const TextStyle(
              fontFamily: AppFonts.fontTitle,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 14),
          _InfoRow(icon: Icons.calendar_today_outlined, text: dateLabel),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.access_time,
            text: formatScheduleTimeRange(context, event),
          ),
          const SizedBox(height: 8),
          _InfoRow(icon: Icons.location_on_outlined, text: event.location.name),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Pill(
                label: context.l10n.translate(event.type.labelKey),
                background: const Color(0xFFF2B705),
                icon: Icons.event_outlined,
              ),
              if (event.status != MemberScheduleStatus.published)
                _Pill(
                  label: context.l10n.translate(event.status.labelKey),
                  background: Colors.grey.shade700,
                  icon: Icons.info_outline,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InformationBody extends StatelessWidget {
  final MemberScheduleEvent event;

  const _InformationBody({required this.event});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _MiniInfo(
          icon: Icons.event_outlined,
          label: l10n.schedule_detail_type,
          value: l10n.translate(event.type.labelKey),
        ),
        const SizedBox(height: 10),
        _MiniInfo(
          icon: Icons.visibility_outlined,
          label: l10n.schedule_detail_visibility,
          value: l10n.translate(event.visibility.labelKey),
        ),
        const SizedBox(height: 10),
        _MiniInfo(
          icon: Icons.flag_outlined,
          label: l10n.schedule_detail_status,
          value: l10n.translate(event.status.labelKey),
        ),
      ],
    );
  }
}

class _DetailsBody extends StatelessWidget {
  final MemberScheduleEvent event;

  const _DetailsBody({required this.event});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final description =
        _hasText(event.description) ? event.description!.trim() : null;
    final director =
        _hasText(event.director.name) ? event.director.name.trim() : null;
    final preacher =
        _hasText(event.preacher?.name) ? event.preacher!.name.trim() : null;

    final hasPeople = director != null || preacher != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (description != null) ...[
          Text(
            description,
            style: TextStyle(
              fontFamily: AppFonts.fontText,
              fontSize: 14,
              height: 1.35,
              color: Colors.grey.shade800,
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (hasPeople) ...[
          Text(
            l10n.schedule_detail_responsibility,
            style: const TextStyle(
              fontFamily: AppFonts.fontTitle,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 18,
            runSpacing: 10,
            children: [
              if (director != null)
                _MiniInfo(
                  icon: Icons.person,
                  label: l10n.schedule_detail_director,
                  value: director,
                ),
              if (preacher != null)
                _MiniInfo(
                  icon: Icons.mic,
                  label: l10n.schedule_detail_preacher,
                  value: preacher,
                ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        if (event.hasTeams) ...[
          Text(
            l10n.member_schedule_detail_teams_title,
            style: const TextStyle(
              fontFamily: AppFonts.fontTitle,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 10),
          ...event.teams
              .where((team) => team.participants.isNotEmpty)
              .map((team) => _TeamRow(team: team)),
        ] else
          Text(
            l10n.member_schedule_detail_no_extra_info,
            style: TextStyle(
              fontFamily: AppFonts.fontText,
              fontSize: 13,
              color: Colors.grey.shade600,
            ),
          ),
      ],
    );
  }
}

class _TeamRow extends StatelessWidget {
  final MemberScheduleTeam team;

  const _TeamRow({required this.team});

  @override
  Widget build(BuildContext context) {
    final names = team.participants
        .map((participant) => participant.name.trim())
        .where((name) => name.isNotEmpty)
        .join(', ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.groups_outlined,
              color: AppColors.purple,
              size: 18,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  team.departmentName,
                  style: const TextStyle(
                    fontFamily: AppFonts.fontSubTitle,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.black,
                  ),
                ),
                if (names.isNotEmpty)
                  Text(
                    names,
                    style: TextStyle(
                      fontFamily: AppFonts.fontText,
                      fontSize: 13,
                      color: Colors.grey.shade800,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final Widget child;

  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black.withAlpha(12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(18),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, color: AppColors.purple, size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontFamily: AppFonts.fontText,
              fontSize: 14,
              height: 1.25,
              color: Colors.grey.shade800,
            ),
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final Color background;
  final IconData icon;

  const _Pill({
    required this.label,
    required this.background,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontFamily: AppFonts.fontSubTitle,
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? trailing;

  const _SectionCard({required this.title, required this.child, this.trailing});

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: AppFonts.fontTitle,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.black,
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _MiniInfo extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MiniInfo({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.purple, size: 18),
        const SizedBox(width: 8),
        Text(
          '$label ',
          style: const TextStyle(
            fontFamily: AppFonts.fontSubTitle,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.black,
          ),
        ),
        Flexible(
          child: Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppFonts.fontText,
              fontSize: 13,
              color: Colors.grey.shade800,
            ),
          ),
        ),
      ],
    );
  }
}
