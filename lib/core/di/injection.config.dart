// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:supabase_flutter/supabase_flutter.dart' as _i454;
import 'package:twogether_app/core/db/app_database.dart' as _i590;
import 'package:twogether_app/core/di/register_module.dart' as _i376;
import 'package:twogether_app/core/events/app_event_bus.dart' as _i333;
import 'package:twogether_app/core/haptics/haptics_cubit.dart' as _i711;
import 'package:twogether_app/core/haptics/haptics_store.dart' as _i798;
import 'package:twogether_app/core/l10n/locale_cubit.dart' as _i955;
import 'package:twogether_app/core/l10n/locale_store.dart' as _i292;
import 'package:twogether_app/core/links/link_opener.dart' as _i74;
import 'package:twogether_app/core/notifications/local_notification_gateway.dart'
    as _i825;
import 'package:twogether_app/core/notifications/notification_gateway.dart'
    as _i761;
import 'package:twogether_app/core/notifications/notification_tap_router.dart'
    as _i374;
import 'package:twogether_app/core/plus/noop_purchase_service.dart' as _i878;
import 'package:twogether_app/core/plus/plugin_revenuecat_client.dart' as _i947;
import 'package:twogether_app/core/plus/plus_access.dart' as _i340;
import 'package:twogether_app/core/plus/purchase_service.dart' as _i1046;
import 'package:twogether_app/core/plus/revenuecat_client.dart' as _i644;
import 'package:twogether_app/core/plus/revenuecat_purchase_service.dart'
    as _i959;
import 'package:twogether_app/core/plus/store_entitlement.dart' as _i410;
import 'package:twogether_app/core/prefs/hint_store.dart' as _i436;
import 'package:twogether_app/core/router/app_router.dart' as _i533;
import 'package:twogether_app/core/router/root_navigator.dart' as _i247;
import 'package:twogether_app/core/session/current_partnership.dart' as _i715;
import 'package:twogether_app/core/session/last_used_list.dart' as _i846;
import 'package:twogether_app/core/share/invite_sharer.dart' as _i943;
import 'package:twogether_app/core/sync/attachment_storage.dart' as _i1050;
import 'package:twogether_app/core/sync/fake_remote_store.dart' as _i592;
import 'package:twogether_app/core/sync/lifecycle_sync.dart' as _i142;
import 'package:twogether_app/core/sync/remote_store.dart' as _i60;
import 'package:twogether_app/core/sync/supabase_attachment_storage.dart'
    as _i511;
import 'package:twogether_app/core/sync/supabase_remote_store.dart' as _i186;
import 'package:twogether_app/core/sync/sync_engine.dart' as _i996;
import 'package:twogether_app/core/testing/fake_attachment_storage.dart'
    as _i497;
import 'package:twogether_app/core/testing/fake_auth_repository.dart' as _i494;
import 'package:twogether_app/core/testing/fake_device_calendar_prefs_store.dart'
    as _i716;
import 'package:twogether_app/core/testing/fake_device_calendar_source.dart'
    as _i42;
import 'package:twogether_app/core/testing/fake_device_token_repository.dart'
    as _i168;
import 'package:twogether_app/core/testing/fake_haptics_store.dart' as _i481;
import 'package:twogether_app/core/testing/fake_hint_store.dart' as _i934;
import 'package:twogether_app/core/testing/fake_locale_store.dart' as _i330;
import 'package:twogether_app/core/testing/fake_notification_gateway.dart'
    as _i965;
import 'package:twogether_app/core/testing/fake_notification_prefs_repository.dart'
    as _i147;
import 'package:twogether_app/core/testing/fake_partnership_repository.dart'
    as _i338;
import 'package:twogether_app/core/testing/fake_photo_picker.dart' as _i1021;
import 'package:twogether_app/core/testing/fake_profile_repository.dart'
    as _i706;
import 'package:twogether_app/core/testing/fake_push_gateway.dart' as _i792;
import 'package:twogether_app/core/testing/fake_theme_mode_store.dart' as _i739;
import 'package:twogether_app/core/theme/theme_mode_cubit.dart' as _i237;
import 'package:twogether_app/core/theme/theme_mode_store.dart' as _i810;
import 'package:twogether_app/core/util/clock.dart' as _i841;
import 'package:twogether_app/features/attachments/data/attachment_files.dart'
    as _i470;
import 'package:twogether_app/features/attachments/data/attachment_uploader.dart'
    as _i38;
import 'package:twogether_app/features/attachments/data/photo_picker.dart'
    as _i277;
import 'package:twogether_app/features/attachments/data/repositories/drift_attachments_repository.dart'
    as _i201;
import 'package:twogether_app/features/attachments/domain/repositories/attachments_repository.dart'
    as _i197;
import 'package:twogether_app/features/auth/data/apple_auth_api.dart' as _i833;
import 'package:twogether_app/features/auth/data/repositories/supabase_auth_repository.dart'
    as _i895;
import 'package:twogether_app/features/auth/domain/repositories/auth_repository.dart'
    as _i99;
import 'package:twogether_app/features/auth/domain/usecases/delete_account_use_case.dart'
    as _i187;
import 'package:twogether_app/features/auth/domain/usecases/send_password_reset_use_case.dart'
    as _i48;
import 'package:twogether_app/features/auth/domain/usecases/sign_in_with_apple_use_case.dart'
    as _i299;
import 'package:twogether_app/features/auth/domain/usecases/sign_in_with_email_use_case.dart'
    as _i14;
import 'package:twogether_app/features/auth/domain/usecases/sign_in_with_google_use_case.dart'
    as _i639;
import 'package:twogether_app/features/auth/domain/usecases/sign_out_use_case.dart'
    as _i127;
import 'package:twogether_app/features/auth/domain/usecases/sign_up_with_email_use_case.dart'
    as _i266;
import 'package:twogether_app/features/auth/presentation/bloc/auth_cubit.dart'
    as _i829;
import 'package:twogether_app/features/calendar/data/device_calendar_prefs_store.dart'
    as _i111;
import 'package:twogether_app/features/calendar/data/plugin_device_calendar_source.dart'
    as _i353;
import 'package:twogether_app/features/calendar/data/reminder_scheduler.dart'
    as _i990;
import 'package:twogether_app/features/calendar/data/repositories/drift_events_repository.dart'
    as _i1015;
import 'package:twogether_app/features/calendar/domain/device_calendar_source.dart'
    as _i322;
import 'package:twogether_app/features/calendar/domain/entities/event.dart'
    as _i839;
import 'package:twogether_app/features/calendar/domain/repositories/events_repository.dart'
    as _i597;
import 'package:twogether_app/features/calendar/domain/usecases/add_event_use_case.dart'
    as _i630;
import 'package:twogether_app/features/calendar/domain/usecases/delete_event_use_case.dart'
    as _i379;
import 'package:twogether_app/features/calendar/domain/usecases/set_pinned_use_case.dart'
    as _i125;
import 'package:twogether_app/features/calendar/domain/usecases/update_event_use_case.dart'
    as _i2;
import 'package:twogether_app/features/calendar/domain/usecases/watch_all_events_use_case.dart'
    as _i1008;
import 'package:twogether_app/features/calendar/domain/usecases/watch_event_use_case.dart'
    as _i352;
import 'package:twogether_app/features/calendar/domain/usecases/watch_past_events_use_case.dart'
    as _i208;
import 'package:twogether_app/features/calendar/domain/usecases/watch_pinned_events_use_case.dart'
    as _i345;
import 'package:twogether_app/features/calendar/domain/usecases/watch_upcoming_events_use_case.dart'
    as _i202;
import 'package:twogether_app/features/calendar/presentation/bloc/add_event_cubit.dart'
    as _i132;
import 'package:twogether_app/features/calendar/presentation/bloc/calendar_cubit.dart'
    as _i351;
import 'package:twogether_app/features/calendar/presentation/bloc/device_calendar_cubit.dart'
    as _i422;
import 'package:twogether_app/features/calendar/presentation/bloc/event_detail_cubit.dart'
    as _i857;
import 'package:twogether_app/features/finance/data/purchase_to_expense_bridge.dart'
    as _i563;
import 'package:twogether_app/features/finance/data/recurring_materializer.dart'
    as _i600;
import 'package:twogether_app/features/finance/data/repositories/drift_finance_repository.dart'
    as _i486;
import 'package:twogether_app/features/finance/domain/repositories/finance_repository.dart'
    as _i627;
import 'package:twogether_app/features/finance/domain/usecases/add_category_use_case.dart'
    as _i532;
import 'package:twogether_app/features/finance/domain/usecases/add_rule_use_case.dart'
    as _i512;
import 'package:twogether_app/features/finance/domain/usecases/add_transaction_use_case.dart'
    as _i935;
import 'package:twogether_app/features/finance/domain/usecases/count_goals_use_case.dart'
    as _i638;
import 'package:twogether_app/features/finance/domain/usecases/create_fund_use_case.dart'
    as _i178;
import 'package:twogether_app/features/finance/domain/usecases/delete_category_use_case.dart'
    as _i373;
import 'package:twogether_app/features/finance/domain/usecases/delete_fund_use_case.dart'
    as _i989;
import 'package:twogether_app/features/finance/domain/usecases/delete_rule_use_case.dart'
    as _i390;
import 'package:twogether_app/features/finance/domain/usecases/delete_transaction_use_case.dart'
    as _i131;
import 'package:twogether_app/features/finance/domain/usecases/rename_category_use_case.dart'
    as _i469;
import 'package:twogether_app/features/finance/domain/usecases/set_rule_active_use_case.dart'
    as _i732;
import 'package:twogether_app/features/finance/domain/usecases/settle_up_use_case.dart'
    as _i799;
import 'package:twogether_app/features/finance/domain/usecases/update_fund_use_case.dart'
    as _i331;
import 'package:twogether_app/features/finance/domain/usecases/update_rule_use_case.dart'
    as _i750;
import 'package:twogether_app/features/finance/domain/usecases/update_transaction_use_case.dart'
    as _i378;
import 'package:twogether_app/features/finance/domain/usecases/watch_categories_use_case.dart'
    as _i796;
import 'package:twogether_app/features/finance/domain/usecases/watch_fund_use_case.dart'
    as _i1009;
import 'package:twogether_app/features/finance/domain/usecases/watch_funds_use_case.dart'
    as _i1069;
import 'package:twogether_app/features/finance/domain/usecases/watch_month_summary_use_case.dart'
    as _i205;
import 'package:twogether_app/features/finance/domain/usecases/watch_month_transactions_use_case.dart'
    as _i554;
import 'package:twogether_app/features/finance/domain/usecases/watch_rules_use_case.dart'
    as _i595;
import 'package:twogether_app/features/finance/domain/usecases/watch_running_balance_use_case.dart'
    as _i745;
import 'package:twogether_app/features/finance/domain/usecases/watch_transactions_use_case.dart'
    as _i124;
import 'package:twogether_app/features/finance/presentation/bloc/add_transaction_cubit.dart'
    as _i542;
import 'package:twogether_app/features/finance/presentation/bloc/add_transaction_prefill.dart'
    as _i887;
import 'package:twogether_app/features/finance/presentation/bloc/categories_cubit.dart'
    as _i722;
import 'package:twogether_app/features/finance/presentation/bloc/finance_cubit.dart'
    as _i668;
import 'package:twogether_app/features/finance/presentation/bloc/fund_detail_cubit.dart'
    as _i547;
import 'package:twogether_app/features/finance/presentation/bloc/recurring_cubit.dart'
    as _i864;
import 'package:twogether_app/features/finance/presentation/bloc/spending_overview_cubit.dart'
    as _i10;
import 'package:twogether_app/features/home/data/drift_partner_activity_repository.dart'
    as _i672;
import 'package:twogether_app/features/home/domain/repositories/partner_activity_repository.dart'
    as _i365;
import 'package:twogether_app/features/home/domain/usecases/watch_partner_activity_use_case.dart'
    as _i851;
import 'package:twogether_app/features/home/presentation/bloc/home_cubit.dart'
    as _i380;
import 'package:twogether_app/features/lists/data/repositories/drift_lists_repository.dart'
    as _i795;
import 'package:twogether_app/features/lists/domain/repositories/lists_repository.dart'
    as _i894;
import 'package:twogether_app/features/lists/domain/usecases/add_item_use_case.dart'
    as _i285;
import 'package:twogether_app/features/lists/domain/usecases/create_list_use_case.dart'
    as _i516;
import 'package:twogether_app/features/lists/domain/usecases/delete_item_use_case.dart'
    as _i182;
import 'package:twogether_app/features/lists/domain/usecases/delete_list_use_case.dart'
    as _i430;
import 'package:twogether_app/features/lists/domain/usecases/get_item_history_use_case.dart'
    as _i95;
import 'package:twogether_app/features/lists/domain/usecases/mark_purchased_use_case.dart'
    as _i759;
import 'package:twogether_app/features/lists/domain/usecases/rename_list_use_case.dart'
    as _i472;
import 'package:twogether_app/features/lists/domain/usecases/reorder_items_use_case.dart'
    as _i872;
import 'package:twogether_app/features/lists/domain/usecases/reorder_lists_use_case.dart'
    as _i923;
import 'package:twogether_app/features/lists/domain/usecases/set_checked_use_case.dart'
    as _i658;
import 'package:twogether_app/features/lists/domain/usecases/set_list_budget_use_case.dart'
    as _i1004;
import 'package:twogether_app/features/lists/domain/usecases/update_item_use_case.dart'
    as _i1006;
import 'package:twogether_app/features/lists/domain/usecases/watch_item_use_case.dart'
    as _i942;
import 'package:twogether_app/features/lists/domain/usecases/watch_items_use_case.dart'
    as _i513;
import 'package:twogether_app/features/lists/domain/usecases/watch_list_use_case.dart'
    as _i797;
import 'package:twogether_app/features/lists/domain/usecases/watch_lists_use_case.dart'
    as _i215;
import 'package:twogether_app/features/lists/presentation/bloc/item_detail_cubit.dart'
    as _i388;
import 'package:twogether_app/features/lists/presentation/bloc/item_suggestions_cubit.dart'
    as _i1063;
import 'package:twogether_app/features/lists/presentation/bloc/list_detail_cubit.dart'
    as _i671;
import 'package:twogether_app/features/lists/presentation/bloc/lists_cubit.dart'
    as _i628;
import 'package:twogether_app/features/lists/presentation/bloc/quick_add_item_cubit.dart'
    as _i484;
import 'package:twogether_app/features/onboarding/domain/first_run_gate.dart'
    as _i135;
import 'package:twogether_app/features/pairing/data/repositories/supabase_partnership_repository.dart'
    as _i620;
import 'package:twogether_app/features/pairing/domain/repositories/partnership_repository.dart'
    as _i129;
import 'package:twogether_app/features/pairing/domain/usecases/create_partnership_use_case.dart'
    as _i734;
import 'package:twogether_app/features/pairing/domain/usecases/disconnect_partnership_use_case.dart'
    as _i875;
import 'package:twogether_app/features/pairing/domain/usecases/join_partnership_use_case.dart'
    as _i149;
import 'package:twogether_app/features/pairing/domain/usecases/set_partnership_currency_use_case.dart'
    as _i652;
import 'package:twogether_app/features/pairing/presentation/bloc/pairing_cubit.dart'
    as _i991;
import 'package:twogether_app/features/profile/data/repositories/supabase_profile_repository.dart'
    as _i1062;
import 'package:twogether_app/features/profile/domain/repositories/profile_repository.dart'
    as _i118;
import 'package:twogether_app/features/profile/presentation/bloc/profile_setup_cubit.dart'
    as _i598;
import 'package:twogether_app/features/push/data/firebase_push_gateway.dart'
    as _i439;
import 'package:twogether_app/features/push/data/push_coordinator.dart'
    as _i522;
import 'package:twogether_app/features/push/data/push_registrar.dart' as _i51;
import 'package:twogether_app/features/push/data/supabase_device_token_repository.dart'
    as _i692;
import 'package:twogether_app/features/push/data/supabase_notification_prefs_repository.dart'
    as _i76;
import 'package:twogether_app/features/push/domain/device_token_repository.dart'
    as _i133;
import 'package:twogether_app/features/push/domain/notification_prefs_repository.dart'
    as _i1022;
import 'package:twogether_app/features/push/domain/push_gateway.dart' as _i964;
import 'package:twogether_app/features/push/domain/push_ui.dart' as _i7;
import 'package:twogether_app/features/push/presentation/bloc/notification_prefs_cubit.dart'
    as _i298;
import 'package:twogether_app/features/push/presentation/root_push_ui.dart'
    as _i448;
import 'package:twogether_app/features/session/presentation/bloc/session_cubit.dart'
    as _i212;
import 'package:twogether_app/features/settings/presentation/bloc/change_currency_cubit.dart'
    as _i994;
import 'package:twogether_app/features/settings/presentation/bloc/delete_account_cubit.dart'
    as _i1070;
import 'package:twogether_app/features/settings/presentation/bloc/sign_out_cubit.dart'
    as _i852;
import 'package:twogether_app/features/shortcuts/data/deep_link_service.dart'
    as _i510;
import 'package:twogether_app/features/shortcuts/data/quick_actions_gateway.dart'
    as _i1013;
import 'package:twogether_app/features/shortcuts/data/quick_actions_service.dart'
    as _i28;
import 'package:twogether_app/features/shortcuts/domain/app_action_dispatcher.dart'
    as _i676;
import 'package:twogether_app/features/shortcuts/domain/app_action_ui.dart'
    as _i432;
import 'package:twogether_app/features/shortcuts/presentation/root_app_action_ui.dart'
    as _i13;
import 'package:twogether_app/features/widgets/data/home_widget_sync_service.dart'
    as _i304;
import 'package:twogether_app/features/widgets/data/home_widget_writer.dart'
    as _i329;

const String _test = 'test';
const String _prod = 'prod';

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.lazySingleton<_i841.Clock>(() => registerModule.clock);
    gh.lazySingleton<_i329.HomeWidgetWriter>(
      () => registerModule.homeWidgetWriter,
    );
    gh.lazySingleton<_i454.SupabaseClient>(() => registerModule.supabase);
    gh.lazySingleton<_i333.AppEventBus>(() => _i333.AppEventBus());
    gh.lazySingleton<_i410.StoreEntitlement>(() => _i410.StoreEntitlement());
    gh.lazySingleton<_i247.RootNavigator>(() => _i247.RootNavigator());
    gh.lazySingleton<_i715.CurrentPartnership>(
      () => _i715.CurrentPartnership(),
    );
    gh.lazySingleton<_i846.LastUsedList>(() => _i846.LastUsedList());
    gh.lazySingleton<_i470.AttachmentFiles>(() => _i470.AttachmentFiles());
    gh.lazySingleton<_i74.LinkOpener>(() => _i74.UrlLauncherLinkOpener());
    gh.lazySingleton<_i133.DeviceTokenRepository>(
      () => _i168.FakeDeviceTokenRepository(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i277.PhotoPicker>(
      () => _i1021.FakePhotoPicker(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i798.HapticsStore>(
      () => _i481.FakeHapticsStore(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i111.DeviceCalendarPrefsStore>(
      () => _i716.FakeDeviceCalendarPrefsStore(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i833.AppleAuthApi>(
      () => _i833.NoopAppleAuthApi(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i810.ThemeModeStore>(
      () => _i739.FakeThemeModeStore(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i761.NotificationGateway>(
      () => _i965.FakeNotificationGateway(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i340.PlusAccess>(
      () => _i340.PlusAccess(
        gh<_i715.CurrentPartnership>(),
        gh<_i841.Clock>(),
        gh<_i410.StoreEntitlement>(),
      ),
    );
    gh.lazySingleton<_i1046.PurchaseService>(
      () => _i878.NoopPurchaseService(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i60.RemoteStore>(
      () => _i186.SupabaseRemoteStore(gh<_i454.SupabaseClient>()),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i60.RemoteStore>(
      () => _i592.FakeRemoteStore(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i1050.AttachmentStorage>(
      () => _i497.FakeAttachmentStorage(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i943.InviteSharer>(() => _i943.SharePlusInviteSharer());
    gh.lazySingleton<_i99.AuthRepository>(
      () => _i494.FakeAuthRepository(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i1013.QuickActionsGateway>(
      () => _i1013.PluginQuickActionsGateway(),
    );
    gh.lazySingleton<_i964.PushGateway>(
      () => _i792.FakePushGateway(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i436.HintStore>(
      () => _i934.FakeHintStore(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i1022.NotificationPrefsRepository>(
      () =>
          _i76.SupabaseNotificationPrefsRepository(gh<_i454.SupabaseClient>()),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i133.DeviceTokenRepository>(
      () => _i692.SupabaseDeviceTokenRepository(gh<_i454.SupabaseClient>()),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i118.ProfileRepository>(
      () => _i706.FakeProfileRepository(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i1022.NotificationPrefsRepository>(
      () => _i147.FakeNotificationPrefsRepository(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i292.LocaleStore>(
      () => _i330.FakeLocaleStore(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i129.PartnershipRepository>(
      () => _i338.FakePartnershipRepository(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i833.AppleAuthApi>(
      () => _i833.SupabaseAppleAuthApi(gh<_i454.SupabaseClient>()),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i510.DeepLinkSource>(
      () => _i510.AppLinksDeepLinkSource(),
    );
    gh.lazySingleton<_i322.DeviceCalendarSource>(
      () => _i42.FakeDeviceCalendarSource(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i1050.AttachmentStorage>(
      () => _i511.SupabaseAttachmentStorage(gh<_i454.SupabaseClient>()),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i533.AppRouter>(
      () => registerModule.router(gh<_i247.RootNavigator>()),
    );
    gh.lazySingleton<_i590.AppDatabase>(
      () => registerModule.testDb,
      registerFor: {_test},
    );
    gh.lazySingleton<_i964.PushGateway>(
      () => _i439.FirebasePushGateway(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i322.DeviceCalendarSource>(
      () => _i353.PluginDeviceCalendarSource(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i761.NotificationGateway>(
      () => _i825.LocalNotificationGateway(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i111.DeviceCalendarPrefsStore>(
      () => _i111.FileDeviceCalendarPrefsStore(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i644.RevenueCatClient>(
      () => _i947.PluginRevenueCatClient(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i590.AppDatabase>(
      () => registerModule.db,
      registerFor: {_prod},
    );
    gh.lazySingleton<_i627.FinanceRepository>(
      () => _i486.DriftFinanceRepository(
        gh<_i590.AppDatabase>(),
        gh<_i715.CurrentPartnership>(),
        gh<_i841.Clock>(),
      ),
    );
    gh.lazySingleton<_i894.ListsRepository>(
      () => _i795.DriftListsRepository(
        gh<_i590.AppDatabase>(),
        gh<_i715.CurrentPartnership>(),
        gh<_i841.Clock>(),
        gh<_i333.AppEventBus>(),
      ),
    );
    gh.lazySingleton<_i277.PhotoPicker>(
      () => _i277.ImagePickerPhotoPicker(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i597.EventsRepository>(
      () => _i1015.DriftEventsRepository(
        gh<_i590.AppDatabase>(),
        gh<_i715.CurrentPartnership>(),
        gh<_i841.Clock>(),
      ),
    );
    gh.lazySingleton<_i810.ThemeModeStore>(
      () => _i810.FileThemeModeStore(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i798.HapticsStore>(
      () => _i798.FileHapticsStore(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i436.HintStore>(
      () => _i436.FileHintStore(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i292.LocaleStore>(
      () => _i292.FileLocaleStore(),
      registerFor: {_prod},
    );
    gh.factory<_i532.AddCategoryUseCase>(
      () => _i532.AddCategoryUseCase(gh<_i627.FinanceRepository>()),
    );
    gh.factory<_i512.AddRuleUseCase>(
      () => _i512.AddRuleUseCase(gh<_i627.FinanceRepository>()),
    );
    gh.factory<_i935.AddTransactionUseCase>(
      () => _i935.AddTransactionUseCase(gh<_i627.FinanceRepository>()),
    );
    gh.factory<_i638.CountGoalsUseCase>(
      () => _i638.CountGoalsUseCase(gh<_i627.FinanceRepository>()),
    );
    gh.factory<_i178.CreateFundUseCase>(
      () => _i178.CreateFundUseCase(gh<_i627.FinanceRepository>()),
    );
    gh.factory<_i373.DeleteCategoryUseCase>(
      () => _i373.DeleteCategoryUseCase(gh<_i627.FinanceRepository>()),
    );
    gh.factory<_i989.DeleteFundUseCase>(
      () => _i989.DeleteFundUseCase(gh<_i627.FinanceRepository>()),
    );
    gh.factory<_i390.DeleteRuleUseCase>(
      () => _i390.DeleteRuleUseCase(gh<_i627.FinanceRepository>()),
    );
    gh.factory<_i131.DeleteTransactionUseCase>(
      () => _i131.DeleteTransactionUseCase(gh<_i627.FinanceRepository>()),
    );
    gh.factory<_i469.RenameCategoryUseCase>(
      () => _i469.RenameCategoryUseCase(gh<_i627.FinanceRepository>()),
    );
    gh.factory<_i732.SetRuleActiveUseCase>(
      () => _i732.SetRuleActiveUseCase(gh<_i627.FinanceRepository>()),
    );
    gh.factory<_i331.UpdateFundUseCase>(
      () => _i331.UpdateFundUseCase(gh<_i627.FinanceRepository>()),
    );
    gh.factory<_i750.UpdateRuleUseCase>(
      () => _i750.UpdateRuleUseCase(gh<_i627.FinanceRepository>()),
    );
    gh.factory<_i378.UpdateTransactionUseCase>(
      () => _i378.UpdateTransactionUseCase(gh<_i627.FinanceRepository>()),
    );
    gh.factory<_i796.WatchCategoriesUseCase>(
      () => _i796.WatchCategoriesUseCase(gh<_i627.FinanceRepository>()),
    );
    gh.factory<_i1009.WatchFundUseCase>(
      () => _i1009.WatchFundUseCase(gh<_i627.FinanceRepository>()),
    );
    gh.factory<_i1069.WatchFundsUseCase>(
      () => _i1069.WatchFundsUseCase(gh<_i627.FinanceRepository>()),
    );
    gh.factory<_i205.WatchMonthSummaryUseCase>(
      () => _i205.WatchMonthSummaryUseCase(gh<_i627.FinanceRepository>()),
    );
    gh.factory<_i554.WatchMonthTransactionsUseCase>(
      () => _i554.WatchMonthTransactionsUseCase(gh<_i627.FinanceRepository>()),
    );
    gh.factory<_i595.WatchRulesUseCase>(
      () => _i595.WatchRulesUseCase(gh<_i627.FinanceRepository>()),
    );
    gh.factory<_i745.WatchRunningBalanceUseCase>(
      () => _i745.WatchRunningBalanceUseCase(gh<_i627.FinanceRepository>()),
    );
    gh.factory<_i124.WatchTransactionsUseCase>(
      () => _i124.WatchTransactionsUseCase(gh<_i627.FinanceRepository>()),
    );
    gh.lazySingleton<_i711.HapticsCubit>(
      () => _i711.HapticsCubit(gh<_i798.HapticsStore>()),
    );
    gh.lazySingleton<_i197.AttachmentsRepository>(
      () => _i201.DriftAttachmentsRepository(
        gh<_i590.AppDatabase>(),
        gh<_i470.AttachmentFiles>(),
        gh<_i277.PhotoPicker>(),
        gh<_i1050.AttachmentStorage>(),
        gh<_i715.CurrentPartnership>(),
        gh<_i841.Clock>(),
      ),
    );
    gh.factory<_i285.AddItemUseCase>(
      () => _i285.AddItemUseCase(gh<_i894.ListsRepository>()),
    );
    gh.factory<_i516.CreateListUseCase>(
      () => _i516.CreateListUseCase(gh<_i894.ListsRepository>()),
    );
    gh.factory<_i182.DeleteItemUseCase>(
      () => _i182.DeleteItemUseCase(gh<_i894.ListsRepository>()),
    );
    gh.factory<_i430.DeleteListUseCase>(
      () => _i430.DeleteListUseCase(gh<_i894.ListsRepository>()),
    );
    gh.factory<_i95.GetItemHistoryUseCase>(
      () => _i95.GetItemHistoryUseCase(gh<_i894.ListsRepository>()),
    );
    gh.factory<_i759.MarkPurchasedUseCase>(
      () => _i759.MarkPurchasedUseCase(gh<_i894.ListsRepository>()),
    );
    gh.factory<_i472.RenameListUseCase>(
      () => _i472.RenameListUseCase(gh<_i894.ListsRepository>()),
    );
    gh.factory<_i872.ReorderItemsUseCase>(
      () => _i872.ReorderItemsUseCase(gh<_i894.ListsRepository>()),
    );
    gh.factory<_i923.ReorderListsUseCase>(
      () => _i923.ReorderListsUseCase(gh<_i894.ListsRepository>()),
    );
    gh.factory<_i658.SetCheckedUseCase>(
      () => _i658.SetCheckedUseCase(gh<_i894.ListsRepository>()),
    );
    gh.factory<_i1004.SetListBudgetUseCase>(
      () => _i1004.SetListBudgetUseCase(gh<_i894.ListsRepository>()),
    );
    gh.factory<_i1006.UpdateItemUseCase>(
      () => _i1006.UpdateItemUseCase(gh<_i894.ListsRepository>()),
    );
    gh.factory<_i942.WatchItemUseCase>(
      () => _i942.WatchItemUseCase(gh<_i894.ListsRepository>()),
    );
    gh.factory<_i513.WatchItemsUseCase>(
      () => _i513.WatchItemsUseCase(gh<_i894.ListsRepository>()),
    );
    gh.factory<_i797.WatchListUseCase>(
      () => _i797.WatchListUseCase(gh<_i894.ListsRepository>()),
    );
    gh.factory<_i215.WatchListsUseCase>(
      () => _i215.WatchListsUseCase(gh<_i894.ListsRepository>()),
    );
    gh.factoryParam<_i671.ListDetailCubit, String, dynamic>(
      (listId, _) => _i671.ListDetailCubit(
        listId,
        gh<_i797.WatchListUseCase>(),
        gh<_i513.WatchItemsUseCase>(),
        gh<_i285.AddItemUseCase>(),
        gh<_i658.SetCheckedUseCase>(),
        gh<_i182.DeleteItemUseCase>(),
        gh<_i872.ReorderItemsUseCase>(),
        gh<_i472.RenameListUseCase>(),
        gh<_i430.DeleteListUseCase>(),
        gh<_i590.AppDatabase>(),
        gh<_i715.CurrentPartnership>(),
        gh<_i846.LastUsedList>(),
        gh<_i1004.SetListBudgetUseCase>(),
      ),
    );
    gh.lazySingleton<_i118.ProfileRepository>(
      () => _i1062.SupabaseProfileRepository(
        gh<_i454.SupabaseClient>(),
        gh<_i590.AppDatabase>(),
      ),
      registerFor: {_prod},
    );
    gh.factory<_i10.SpendingOverviewCubit>(
      () => _i10.SpendingOverviewCubit(
        gh<_i554.WatchMonthTransactionsUseCase>(),
        gh<_i796.WatchCategoriesUseCase>(),
        gh<_i841.Clock>(),
        gh<_i715.CurrentPartnership>(),
        gh<_i590.AppDatabase>(),
      ),
    );
    gh.lazySingleton<_i955.LocaleCubit>(
      () => _i955.LocaleCubit(gh<_i292.LocaleStore>()),
    );
    gh.factory<_i1063.ItemSuggestionsCubit>(
      () => _i1063.ItemSuggestionsCubit(
        gh<_i95.GetItemHistoryUseCase>(),
        gh<_i841.Clock>(),
      ),
    );
    gh.lazySingleton<_i129.PartnershipRepository>(
      () => _i620.SupabasePartnershipRepository(
        gh<_i454.SupabaseClient>(),
        gh<_i590.AppDatabase>(),
      ),
      registerFor: {_prod},
    );
    gh.factory<_i630.AddEventUseCase>(
      () => _i630.AddEventUseCase(gh<_i597.EventsRepository>()),
    );
    gh.factory<_i379.DeleteEventUseCase>(
      () => _i379.DeleteEventUseCase(gh<_i597.EventsRepository>()),
    );
    gh.factory<_i125.SetPinnedUseCase>(
      () => _i125.SetPinnedUseCase(gh<_i597.EventsRepository>()),
    );
    gh.factory<_i2.UpdateEventUseCase>(
      () => _i2.UpdateEventUseCase(gh<_i597.EventsRepository>()),
    );
    gh.factory<_i1008.WatchAllEventsUseCase>(
      () => _i1008.WatchAllEventsUseCase(gh<_i597.EventsRepository>()),
    );
    gh.factory<_i352.WatchEventUseCase>(
      () => _i352.WatchEventUseCase(gh<_i597.EventsRepository>()),
    );
    gh.factory<_i208.WatchPastEventsUseCase>(
      () => _i208.WatchPastEventsUseCase(gh<_i597.EventsRepository>()),
    );
    gh.factory<_i345.WatchPinnedEventsUseCase>(
      () => _i345.WatchPinnedEventsUseCase(gh<_i597.EventsRepository>()),
    );
    gh.factory<_i202.WatchUpcomingEventsUseCase>(
      () => _i202.WatchUpcomingEventsUseCase(gh<_i597.EventsRepository>()),
    );
    gh.lazySingleton<_i563.PurchaseToExpenseBridge>(
      () => _i563.PurchaseToExpenseBridge(
        gh<_i333.AppEventBus>(),
        gh<_i247.RootNavigator>(),
        gh<_i894.ListsRepository>(),
      ),
    );
    gh.factory<_i734.CreatePartnershipUseCase>(
      () => _i734.CreatePartnershipUseCase(gh<_i129.PartnershipRepository>()),
    );
    gh.factory<_i875.DisconnectPartnershipUseCase>(
      () =>
          _i875.DisconnectPartnershipUseCase(gh<_i129.PartnershipRepository>()),
    );
    gh.factory<_i149.JoinPartnershipUseCase>(
      () => _i149.JoinPartnershipUseCase(gh<_i129.PartnershipRepository>()),
    );
    gh.factory<_i799.SettleUpUseCase>(
      () => _i799.SettleUpUseCase(
        gh<_i627.FinanceRepository>(),
        gh<_i715.CurrentPartnership>(),
        gh<_i841.Clock>(),
      ),
    );
    gh.lazySingleton<_i422.DeviceCalendarCubit>(
      () => _i422.DeviceCalendarCubit(
        gh<_i322.DeviceCalendarSource>(),
        gh<_i111.DeviceCalendarPrefsStore>(),
      ),
    );
    gh.lazySingleton<_i432.AppActionUi>(
      () => _i13.RootAppActionUi(
        gh<_i247.RootNavigator>(),
        gh<_i533.AppRouter>(),
      ),
    );
    gh.factory<_i135.FirstRunGate>(
      () => _i135.FirstRunGate(
        gh<_i436.HintStore>(),
        gh<_i715.CurrentPartnership>(),
        gh<_i215.WatchListsUseCase>(),
        gh<_i1008.WatchAllEventsUseCase>(),
        gh<_i124.WatchTransactionsUseCase>(),
      ),
    );
    gh.factoryParam<_i547.FundDetailCubit, String, dynamic>(
      (fundId, _) => _i547.FundDetailCubit(
        fundId,
        gh<_i1009.WatchFundUseCase>(),
        gh<_i124.WatchTransactionsUseCase>(),
        gh<_i989.DeleteFundUseCase>(),
        gh<_i715.CurrentPartnership>(),
        gh<_i590.AppDatabase>(),
      ),
    );
    gh.factoryParam<_i857.EventDetailCubit, String, dynamic>(
      (eventId, _) => _i857.EventDetailCubit(
        eventId,
        gh<_i352.WatchEventUseCase>(),
        gh<_i125.SetPinnedUseCase>(),
        gh<_i379.DeleteEventUseCase>(),
        gh<_i841.Clock>(),
      ),
    );
    gh.factoryParam<
      _i542.AddTransactionCubit,
      _i887.AddTransactionPrefill?,
      dynamic
    >(
      (prefill, _) => _i542.AddTransactionCubit(
        prefill,
        gh<_i796.WatchCategoriesUseCase>(),
        gh<_i1069.WatchFundsUseCase>(),
        gh<_i1009.WatchFundUseCase>(),
        gh<_i124.WatchTransactionsUseCase>(),
        gh<_i935.AddTransactionUseCase>(),
        gh<_i378.UpdateTransactionUseCase>(),
        gh<_i131.DeleteTransactionUseCase>(),
        gh<_i841.Clock>(),
        gh<_i715.CurrentPartnership>(),
        gh<_i590.AppDatabase>(),
        gh<_i197.AttachmentsRepository>(),
      ),
    );
    gh.lazySingleton<_i51.PushRegistrar>(
      () => _i51.PushRegistrar(
        gh<_i964.PushGateway>(),
        gh<_i133.DeviceTokenRepository>(),
        gh<_i1022.NotificationPrefsRepository>(),
        gh<_i955.LocaleCubit>(),
      ),
    );
    gh.factory<_i628.ListsCubit>(
      () => _i628.ListsCubit(
        gh<_i215.WatchListsUseCase>(),
        gh<_i516.CreateListUseCase>(),
        gh<_i430.DeleteListUseCase>(),
        gh<_i923.ReorderListsUseCase>(),
        gh<_i715.CurrentPartnership>(),
      ),
    );
    gh.lazySingleton<_i996.SyncEngine>(
      () => _i996.SyncEngine(
        gh<_i590.AppDatabase>(),
        gh<_i60.RemoteStore>(),
        gh<_i841.Clock>(),
      ),
    );
    gh.lazySingleton<_i365.PartnerActivityRepository>(
      () => _i672.DriftPartnerActivityRepository(
        gh<_i590.AppDatabase>(),
        gh<_i715.CurrentPartnership>(),
      ),
    );
    gh.lazySingleton<_i237.ThemeModeCubit>(
      () => _i237.ThemeModeCubit(gh<_i810.ThemeModeStore>()),
    );
    gh.lazySingleton<_i600.RecurringMaterializer>(
      () => _i600.RecurringMaterializer(
        gh<_i627.FinanceRepository>(),
        gh<_i841.Clock>(),
      ),
    );
    gh.factoryParam<_i388.ItemDetailCubit, String, dynamic>(
      (itemId, _) => _i388.ItemDetailCubit(
        itemId,
        gh<_i942.WatchItemUseCase>(),
        gh<_i1006.UpdateItemUseCase>(),
        gh<_i759.MarkPurchasedUseCase>(),
        gh<_i197.AttachmentsRepository>(),
        gh<_i590.AppDatabase>(),
        gh<_i715.CurrentPartnership>(),
        gh<_i658.SetCheckedUseCase>(),
        gh<_i182.DeleteItemUseCase>(),
      ),
    );
    gh.factoryParam<_i132.AddEventCubit, _i839.Event?, DateTime?>(
      (editing, initialDay) => _i132.AddEventCubit(
        editing,
        initialDay,
        gh<_i630.AddEventUseCase>(),
        gh<_i2.UpdateEventUseCase>(),
        gh<_i379.DeleteEventUseCase>(),
        gh<_i841.Clock>(),
      ),
    );
    gh.factory<_i484.QuickAddItemCubit>(
      () => _i484.QuickAddItemCubit(
        gh<_i215.WatchListsUseCase>(),
        gh<_i285.AddItemUseCase>(),
        gh<_i846.LastUsedList>(),
      ),
    );
    gh.lazySingleton<_i38.AttachmentUploader>(
      () => _i38.AttachmentUploader(
        gh<_i590.AppDatabase>(),
        gh<_i1050.AttachmentStorage>(),
        gh<_i715.CurrentPartnership>(),
        gh<_i841.Clock>(),
      ),
    );
    gh.factory<_i652.SetPartnershipCurrencyUseCase>(
      () => _i652.SetPartnershipCurrencyUseCase(
        gh<_i129.PartnershipRepository>(),
        gh<_i715.CurrentPartnership>(),
      ),
    );
    gh.factory<_i991.PairingCubit>(
      () => _i991.PairingCubit(
        gh<_i734.CreatePartnershipUseCase>(),
        gh<_i149.JoinPartnershipUseCase>(),
        gh<_i129.PartnershipRepository>(),
        gh<_i590.AppDatabase>(),
        gh<_i715.CurrentPartnership>(),
      ),
    );
    gh.factory<_i722.CategoriesCubit>(
      () => _i722.CategoriesCubit(
        gh<_i796.WatchCategoriesUseCase>(),
        gh<_i532.AddCategoryUseCase>(),
        gh<_i469.RenameCategoryUseCase>(),
        gh<_i373.DeleteCategoryUseCase>(),
      ),
    );
    gh.factory<_i668.FinanceCubit>(
      () => _i668.FinanceCubit(
        gh<_i205.WatchMonthSummaryUseCase>(),
        gh<_i124.WatchTransactionsUseCase>(),
        gh<_i796.WatchCategoriesUseCase>(),
        gh<_i1069.WatchFundsUseCase>(),
        gh<_i745.WatchRunningBalanceUseCase>(),
        gh<_i131.DeleteTransactionUseCase>(),
        gh<_i799.SettleUpUseCase>(),
        gh<_i841.Clock>(),
        gh<_i715.CurrentPartnership>(),
        gh<_i590.AppDatabase>(),
      ),
    );
    gh.lazySingleton<_i990.ReminderScheduler>(
      () => _i990.ReminderScheduler(
        gh<_i597.EventsRepository>(),
        gh<_i761.NotificationGateway>(),
        gh<_i841.Clock>(),
      ),
    );
    gh.factory<_i598.ProfileSetupCubit>(
      () => _i598.ProfileSetupCubit(gh<_i118.ProfileRepository>()),
    );
    gh.lazySingleton<_i99.AuthRepository>(
      () => _i895.SupabaseAuthRepository(
        gh<_i454.SupabaseClient>(),
        gh<_i51.PushRegistrar>(),
        gh<_i833.AppleAuthApi>(),
      ),
      registerFor: {_prod},
    );
    gh.factory<_i851.WatchPartnerActivityUseCase>(
      () => _i851.WatchPartnerActivityUseCase(
        gh<_i365.PartnerActivityRepository>(),
        gh<_i841.Clock>(),
      ),
    );
    gh.factory<_i298.NotificationPrefsCubit>(
      () => _i298.NotificationPrefsCubit(
        gh<_i1022.NotificationPrefsRepository>(),
        gh<_i51.PushRegistrar>(),
      ),
    );
    gh.lazySingleton<_i142.LifecycleSync>(
      () => _i142.LifecycleSync(gh<_i996.SyncEngine>(), gh<_i60.RemoteStore>()),
    );
    gh.factory<_i187.DeleteAccountUseCase>(
      () => _i187.DeleteAccountUseCase(
        gh<_i99.AuthRepository>(),
        gh<_i833.AppleAuthApi>(),
      ),
    );
    gh.factory<_i351.CalendarCubit>(
      () => _i351.CalendarCubit(
        gh<_i1008.WatchAllEventsUseCase>(),
        gh<_i208.WatchPastEventsUseCase>(),
        gh<_i379.DeleteEventUseCase>(),
        gh<_i125.SetPinnedUseCase>(),
        gh<_i841.Clock>(),
        gh<_i422.DeviceCalendarCubit>(),
        gh<_i322.DeviceCalendarSource>(),
      ),
    );
    gh.factory<_i48.SendPasswordResetUseCase>(
      () => _i48.SendPasswordResetUseCase(gh<_i99.AuthRepository>()),
    );
    gh.factory<_i299.SignInWithAppleUseCase>(
      () => _i299.SignInWithAppleUseCase(gh<_i99.AuthRepository>()),
    );
    gh.factory<_i14.SignInWithEmailUseCase>(
      () => _i14.SignInWithEmailUseCase(gh<_i99.AuthRepository>()),
    );
    gh.factory<_i639.SignInWithGoogleUseCase>(
      () => _i639.SignInWithGoogleUseCase(gh<_i99.AuthRepository>()),
    );
    gh.factory<_i127.SignOutUseCase>(
      () => _i127.SignOutUseCase(gh<_i99.AuthRepository>()),
    );
    gh.factory<_i266.SignUpWithEmailUseCase>(
      () => _i266.SignUpWithEmailUseCase(gh<_i99.AuthRepository>()),
    );
    gh.lazySingleton<_i1046.PurchaseService>(
      () => _i959.RevenueCatPurchaseService(
        gh<_i644.RevenueCatClient>(),
        gh<_i410.StoreEntitlement>(),
        gh<_i715.CurrentPartnership>(),
        gh<_i99.AuthRepository>(),
        gh<_i841.Clock>(),
      ),
      registerFor: {_prod},
    );
    gh.factory<_i864.RecurringCubit>(
      () => _i864.RecurringCubit(
        gh<_i595.WatchRulesUseCase>(),
        gh<_i796.WatchCategoriesUseCase>(),
        gh<_i1069.WatchFundsUseCase>(),
        gh<_i732.SetRuleActiveUseCase>(),
        gh<_i390.DeleteRuleUseCase>(),
        gh<_i715.CurrentPartnership>(),
        gh<_i590.AppDatabase>(),
        gh<_i600.RecurringMaterializer>(),
      ),
    );
    gh.factory<_i380.HomeCubit>(
      () => _i380.HomeCubit(
        gh<_i215.WatchListsUseCase>(),
        gh<_i745.WatchRunningBalanceUseCase>(),
        gh<_i202.WatchUpcomingEventsUseCase>(),
        gh<_i345.WatchPinnedEventsUseCase>(),
        gh<_i799.SettleUpUseCase>(),
        gh<_i851.WatchPartnerActivityUseCase>(),
        gh<_i841.Clock>(),
        gh<_i715.CurrentPartnership>(),
        gh<_i590.AppDatabase>(),
      ),
    );
    gh.factory<_i829.AuthCubit>(
      () => _i829.AuthCubit(
        gh<_i299.SignInWithAppleUseCase>(),
        gh<_i639.SignInWithGoogleUseCase>(),
        gh<_i14.SignInWithEmailUseCase>(),
        gh<_i266.SignUpWithEmailUseCase>(),
        gh<_i48.SendPasswordResetUseCase>(),
        gh<_i127.SignOutUseCase>(),
      ),
    );
    gh.lazySingleton<_i212.SessionCubit>(
      () => _i212.SessionCubit(
        gh<_i99.AuthRepository>(),
        gh<_i118.ProfileRepository>(),
        gh<_i129.PartnershipRepository>(),
        gh<_i996.SyncEngine>(),
        gh<_i590.AppDatabase>(),
        gh<_i715.CurrentPartnership>(),
        gh<_i38.AttachmentUploader>(),
        gh<_i142.LifecycleSync>(),
        gh<_i600.RecurringMaterializer>(),
        gh<_i563.PurchaseToExpenseBridge>(),
        gh<_i990.ReminderScheduler>(),
      ),
    );
    gh.factory<_i994.ChangeCurrencyCubit>(
      () => _i994.ChangeCurrencyCubit(
        gh<_i652.SetPartnershipCurrencyUseCase>(),
        gh<_i212.SessionCubit>(),
        gh<_i715.CurrentPartnership>(),
      ),
    );
    gh.factory<_i852.SignOutCubit>(
      () => _i852.SignOutCubit(
        gh<_i996.SyncEngine>(),
        gh<_i590.AppDatabase>(),
        gh<_i127.SignOutUseCase>(),
        gh<_i212.SessionCubit>(),
      ),
    );
    gh.lazySingleton<_i304.HomeWidgetSyncService>(
      () => _i304.HomeWidgetSyncService(
        gh<_i212.SessionCubit>(),
        gh<_i329.HomeWidgetWriter>(),
        gh<_i745.WatchRunningBalanceUseCase>(),
        gh<_i202.WatchUpcomingEventsUseCase>(),
        gh<_i215.WatchListsUseCase>(),
        gh<_i513.WatchItemsUseCase>(),
        gh<_i846.LastUsedList>(),
        gh<_i715.CurrentPartnership>(),
        gh<_i590.AppDatabase>(),
        gh<_i955.LocaleCubit>(),
        gh<_i841.Clock>(),
        gh<_i340.PlusAccess>(),
      ),
    );
    gh.factory<_i1070.DeleteAccountCubit>(
      () => _i1070.DeleteAccountCubit(
        gh<_i996.SyncEngine>(),
        gh<_i187.DeleteAccountUseCase>(),
        gh<_i212.SessionCubit>(),
      ),
    );
    gh.lazySingleton<_i676.AppActionDispatcher>(
      () => _i676.AppActionDispatcher(
        gh<_i212.SessionCubit>(),
        gh<_i215.WatchListsUseCase>(),
        gh<_i285.AddItemUseCase>(),
        gh<_i846.LastUsedList>(),
        gh<_i432.AppActionUi>(),
      ),
    );
    gh.lazySingleton<_i7.PushUi>(
      () => _i448.RootPushUi(
        gh<_i247.RootNavigator>(),
        gh<_i533.AppRouter>(),
        gh<_i676.AppActionDispatcher>(),
      ),
    );
    gh.lazySingleton<_i374.NotificationTapRouter>(
      () => _i374.NotificationTapRouter(
        gh<_i761.NotificationGateway>(),
        gh<_i247.RootNavigator>(),
        gh<_i964.PushGateway>(),
        gh<_i676.AppActionDispatcher>(),
      ),
    );
    gh.lazySingleton<_i28.QuickActionsService>(
      () => _i28.QuickActionsService(
        gh<_i1013.QuickActionsGateway>(),
        gh<_i676.AppActionDispatcher>(),
        gh<_i212.SessionCubit>(),
        gh<_i215.WatchListsUseCase>(),
        gh<_i955.LocaleCubit>(),
      ),
    );
    gh.lazySingleton<_i510.DeepLinkService>(
      () => _i510.DeepLinkService(
        gh<_i510.DeepLinkSource>(),
        gh<_i676.AppActionDispatcher>(),
      ),
    );
    gh.lazySingleton<_i522.PushCoordinator>(
      () => _i522.PushCoordinator(
        gh<_i964.PushGateway>(),
        gh<_i51.PushRegistrar>(),
        gh<_i212.SessionCubit>(),
        gh<_i7.PushUi>(),
        gh<_i955.LocaleCubit>(),
        gh<_i436.HintStore>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i376.RegisterModule {}
