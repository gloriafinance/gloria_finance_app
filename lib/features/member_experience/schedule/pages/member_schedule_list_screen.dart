import 'package:gloria_finance/core/theme/app_color.dart';
import 'package:gloria_finance/core/theme/app_fonts.dart';
import 'package:gloria_finance/core/utils/app_localizations_ext.dart';
import 'package:gloria_finance/features/member_experience/schedule/models/member_schedule_event.dart';
import 'package:gloria_finance/features/member_experience/schedule/store/member_schedule_store.dart';
import 'package:gloria_finance/features/member_experience/schedule/utils/member_schedule_formatters.dart';
import 'package:gloria_finance/features/member_experience/widgets/member_header.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class MemberScheduleListScreen extends StatefulWidget {
  const MemberScheduleListScreen({super.key});

  @override
  State<MemberScheduleListScreen> createState() =>
      _MemberScheduleListScreenState();
}

class _MemberScheduleListScreenState extends State<MemberScheduleListScreen> {
  late final MemberScheduleStore _store;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _store = MemberScheduleStore()..load();
    _scrollController.addListener(_loadMoreIfNeeded);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_loadMoreIfNeeded)
      ..dispose();
    _store.dispose();
    super.dispose();
  }

  void _loadMoreIfNeeded() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      _store.loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ChangeNotifierProvider<MemberScheduleStore>.value(
      value: _store,
      child: Consumer<MemberScheduleStore>(
        builder: (context, store, child) {
          return RefreshIndicator(
            onRefresh: store.load,
            child: ListView(
              controller: _scrollController,
              children: [
                MemberHeaderWidget(
                  title: l10n.schedule_list_title,
                  onBack: () => context.pop(),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Text(
                        l10n.member_home_upcoming_events_title,
                        style: const TextStyle(
                          fontFamily: AppFonts.fontTitle,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildBody(context, store),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, MemberScheduleStore store) {
    final l10n = context.l10n;

    if (store.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (store.hasError && store.events.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            Text(
              l10n.member_schedule_error_message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppFonts.fontText,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 8),
            TextButton(onPressed: store.load, child: Text(l10n.common_retry)),
          ],
        ),
      );
    }

    if (store.events.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(l10n.member_home_upcoming_events_empty),
      );
    }

    return Column(
      children: [
        ...store.events.map(
          (event) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: _MemberScheduleCard(
              event: event,
              onTap:
                  () => context.push('/member/schedule/detail', extra: event),
            ),
          ),
        ),
        if (store.isLoadingMore)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
      ],
    );
  }
}

class _MemberScheduleCard extends StatelessWidget {
  final MemberScheduleEvent event;
  final VoidCallback onTap;

  const _MemberScheduleCard({required this.event, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final start = event.startsAt.toLocal();

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black.withAlpha(12)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(18),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: AppColors.purple,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    start.day.toString().padLeft(2, '0'),
                    style: const TextStyle(
                      fontFamily: AppFonts.fontTitle,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatScheduleMonth(context, event.startsAt),
                    style: const TextStyle(
                      fontFamily: AppFonts.fontSubTitle,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.0,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: AppFonts.fontTitle,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatScheduleTimeRange(context, event),
                    style: TextStyle(
                      fontFamily: AppFonts.fontSubTitle,
                      fontSize: 13,
                      color: AppColors.black.withAlpha(200),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    event.location.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppFonts.fontSubTitle,
                      fontSize: 13,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.translate(event.type.labelKey),
                    style: TextStyle(
                      fontFamily: AppFonts.fontSubTitle,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.purple,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}
