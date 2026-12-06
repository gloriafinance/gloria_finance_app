import 'package:gloria_finance/core/layout/state/navigator_member_state.dart';
import 'package:gloria_finance/features/auth/pages/login/store/auth_session_store.dart';
import 'package:gloria_finance/features/member_experience/notifications/push_notification_manager.dart';
import 'package:gloria_finance/features/member_experience/shared/store/availability_accounts_list_store.dart';
import 'package:gloria_finance/features/member_experience/shared/store/financial_concept_store.dart';

import 'locale_store.dart';

/// Stores que la app de miembros necesita. No depende del módulo ERP, así que
/// ese módulo puede eliminarse sin romper este binario.
class MemberStoreManager {
  static final MemberStoreManager _instance = MemberStoreManager._internal();

  factory MemberStoreManager() => _instance;

  MemberStoreManager._internal();

  final localeStore = LocaleStore();
  final pushNotificationManager = PushNotificationManager();
  late final authSessionStore = AuthSessionStore(
    localeStore: localeStore,
    pushNotificationManager: pushNotificationManager,
  );
  final navigatorMemberNotifier = NavigatorMemberNotifier();
  final financialConceptStore = FinancialConceptStore();
  final availabilityAccountsListStore = AvailabilityAccountsListStore();
}
