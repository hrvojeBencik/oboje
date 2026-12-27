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
import 'package:oboje_app/core/analytics/session_analytics.dart' as _i993;
import 'package:oboje_app/core/attribution/install_attribution.dart' as _i354;
import 'package:oboje_app/core/attribution/install_attribution_store.dart'
    as _i694;
import 'package:oboje_app/core/attribution/install_referrer_reader.dart'
    as _i299;
import 'package:oboje_app/core/db/app_database.dart' as _i674;
import 'package:oboje_app/core/di/register_module.dart' as _i1022;
import 'package:oboje_app/core/events/app_event_bus.dart' as _i283;
import 'package:oboje_app/core/haptics/haptics_cubit.dart' as _i709;
import 'package:oboje_app/core/haptics/haptics_store.dart' as _i5;
import 'package:oboje_app/core/l10n/locale_cubit.dart' as _i303;
import 'package:oboje_app/core/l10n/locale_store.dart' as _i797;
import 'package:oboje_app/core/links/link_opener.dart' as _i223;
import 'package:oboje_app/core/notifications/local_notification_gateway.dart'
    as _i573;
import 'package:oboje_app/core/notifications/notification_gateway.dart' as _i21;
import 'package:oboje_app/core/notifications/notification_tap_router.dart'
    as _i56;
import 'package:oboje_app/core/plus/noop_purchase_service.dart' as _i450;
import 'package:oboje_app/core/plus/plugin_revenuecat_client.dart' as _i480;
import 'package:oboje_app/core/plus/plus_access.dart' as _i926;
import 'package:oboje_app/core/plus/plus_sync_api.dart' as _i1059;
import 'package:oboje_app/core/plus/purchase_service.dart' as _i574;
import 'package:oboje_app/core/plus/revenuecat_client.dart' as _i624;
import 'package:oboje_app/core/plus/revenuecat_purchase_service.dart' as _i282;
import 'package:oboje_app/core/plus/store_entitlement.dart' as _i548;
import 'package:oboje_app/core/prefs/budget_alert_prefs_store.dart' as _i784;
import 'package:oboje_app/core/prefs/checkin_prefs_store.dart' as _i291;
import 'package:oboje_app/core/prefs/hint_store.dart' as _i504;
import 'package:oboje_app/core/prefs/last_seen_version_store.dart' as _i938;
import 'package:oboje_app/core/review/review_prompt_store.dart' as _i394;
import 'package:oboje_app/core/review/review_prompter.dart' as _i48;
import 'package:oboje_app/core/review/review_requester.dart' as _i438;
import 'package:oboje_app/core/router/app_router.dart' as _i224;
import 'package:oboje_app/core/router/root_navigator.dart' as _i372;
import 'package:oboje_app/core/session/current_partnership.dart' as _i606;
import 'package:oboje_app/core/session/last_used_list.dart' as _i365;
import 'package:oboje_app/core/share/file_sharer.dart' as _i871;
import 'package:oboje_app/core/share/invite_sharer.dart' as _i565;
import 'package:oboje_app/core/sync/attachment_storage.dart' as _i1058;
import 'package:oboje_app/core/sync/fake_remote_store.dart' as _i734;
import 'package:oboje_app/core/sync/initial_pull_signal.dart' as _i281;
import 'package:oboje_app/core/sync/lifecycle_sync.dart' as _i92;
import 'package:oboje_app/core/sync/remote_store.dart' as _i991;
import 'package:oboje_app/core/sync/supabase_attachment_storage.dart' as _i834;
import 'package:oboje_app/core/sync/supabase_remote_store.dart' as _i629;
import 'package:oboje_app/core/sync/sync_engine.dart' as _i951;
import 'package:oboje_app/core/testing/fake_attachment_storage.dart' as _i534;
import 'package:oboje_app/core/testing/fake_auth_repository.dart' as _i442;
import 'package:oboje_app/core/testing/fake_avatar_storage.dart' as _i1043;
import 'package:oboje_app/core/testing/fake_budget_alert_prefs_store.dart'
    as _i72;
import 'package:oboje_app/core/testing/fake_checkin_prefs_store.dart' as _i536;
import 'package:oboje_app/core/testing/fake_device_calendar_prefs_store.dart'
    as _i1030;
import 'package:oboje_app/core/testing/fake_device_calendar_source.dart'
    as _i496;
import 'package:oboje_app/core/testing/fake_device_token_repository.dart'
    as _i300;
import 'package:oboje_app/core/testing/fake_export_directory.dart' as _i144;
import 'package:oboje_app/core/testing/fake_file_sharer.dart' as _i53;
import 'package:oboje_app/core/testing/fake_haptics_store.dart' as _i747;
import 'package:oboje_app/core/testing/fake_hint_store.dart' as _i215;
import 'package:oboje_app/core/testing/fake_install_attribution.dart' as _i924;
import 'package:oboje_app/core/testing/fake_last_seen_version_store.dart'
    as _i290;
import 'package:oboje_app/core/testing/fake_locale_store.dart' as _i490;
import 'package:oboje_app/core/testing/fake_notification_gateway.dart' as _i70;
import 'package:oboje_app/core/testing/fake_notification_prefs_repository.dart'
    as _i182;
import 'package:oboje_app/core/testing/fake_partnership_repository.dart'
    as _i284;
import 'package:oboje_app/core/testing/fake_photo_picker.dart' as _i285;
import 'package:oboje_app/core/testing/fake_profile_repository.dart' as _i529;
import 'package:oboje_app/core/testing/fake_push_gateway.dart' as _i389;
import 'package:oboje_app/core/testing/fake_remote_photo_fetcher.dart' as _i71;
import 'package:oboje_app/core/testing/fake_review_prompt_store.dart' as _i1072;
import 'package:oboje_app/core/testing/fake_review_requester.dart' as _i982;
import 'package:oboje_app/core/testing/fake_scan_feedback_repository.dart'
    as _i332;
import 'package:oboje_app/core/testing/fake_text_recognizer.dart' as _i533;
import 'package:oboje_app/core/testing/fake_theme_mode_store.dart' as _i889;
import 'package:oboje_app/core/theme/theme_mode_cubit.dart' as _i7;
import 'package:oboje_app/core/theme/theme_mode_store.dart' as _i233;
import 'package:oboje_app/core/util/clock.dart' as _i34;
import 'package:oboje_app/features/attachments/data/attachment_files.dart'
    as _i1041;
import 'package:oboje_app/features/attachments/data/attachment_uploader.dart'
    as _i210;
import 'package:oboje_app/features/attachments/data/photo_picker.dart' as _i101;
import 'package:oboje_app/features/attachments/data/repositories/drift_attachments_repository.dart'
    as _i914;
import 'package:oboje_app/features/attachments/domain/repositories/attachments_repository.dart'
    as _i886;
import 'package:oboje_app/features/auth/data/apple_auth_api.dart' as _i306;
import 'package:oboje_app/features/auth/data/repositories/supabase_auth_repository.dart'
    as _i591;
import 'package:oboje_app/features/auth/domain/repositories/auth_repository.dart'
    as _i161;
import 'package:oboje_app/features/auth/domain/usecases/delete_account_use_case.dart'
    as _i380;
import 'package:oboje_app/features/auth/domain/usecases/send_password_reset_use_case.dart'
    as _i19;
import 'package:oboje_app/features/auth/domain/usecases/sign_in_with_apple_use_case.dart'
    as _i884;
import 'package:oboje_app/features/auth/domain/usecases/sign_in_with_email_use_case.dart'
    as _i1071;
import 'package:oboje_app/features/auth/domain/usecases/sign_in_with_google_use_case.dart'
    as _i676;
import 'package:oboje_app/features/auth/domain/usecases/sign_out_use_case.dart'
    as _i1069;
import 'package:oboje_app/features/auth/domain/usecases/sign_up_with_email_use_case.dart'
    as _i556;
import 'package:oboje_app/features/auth/presentation/bloc/auth_cubit.dart'
    as _i119;
import 'package:oboje_app/features/calendar/data/device_calendar_prefs_store.dart'
    as _i965;
import 'package:oboje_app/features/calendar/data/phone_sync/phone_calendar_link_store.dart'
    as _i322;
import 'package:oboje_app/features/calendar/data/phone_sync/phone_calendar_sync_service.dart'
    as _i662;
import 'package:oboje_app/features/calendar/data/plugin_device_calendar_source.dart'
    as _i524;
import 'package:oboje_app/features/calendar/data/reminder_scheduler.dart'
    as _i612;
import 'package:oboje_app/features/calendar/data/repositories/drift_events_repository.dart'
    as _i944;
import 'package:oboje_app/features/calendar/domain/device_calendar_source.dart'
    as _i792;
import 'package:oboje_app/features/calendar/domain/entities/event.dart'
    as _i675;
import 'package:oboje_app/features/calendar/domain/repositories/events_repository.dart'
    as _i818;
import 'package:oboje_app/features/calendar/domain/usecases/add_event_use_case.dart'
    as _i244;
import 'package:oboje_app/features/calendar/domain/usecases/delete_event_use_case.dart'
    as _i150;
import 'package:oboje_app/features/calendar/domain/usecases/set_pinned_use_case.dart'
    as _i73;
import 'package:oboje_app/features/calendar/domain/usecases/update_event_use_case.dart'
    as _i714;
import 'package:oboje_app/features/calendar/domain/usecases/watch_all_events_use_case.dart'
    as _i74;
import 'package:oboje_app/features/calendar/domain/usecases/watch_event_use_case.dart'
    as _i880;
import 'package:oboje_app/features/calendar/domain/usecases/watch_past_events_use_case.dart'
    as _i822;
import 'package:oboje_app/features/calendar/domain/usecases/watch_pinned_events_use_case.dart'
    as _i26;
import 'package:oboje_app/features/calendar/domain/usecases/watch_upcoming_events_use_case.dart'
    as _i778;
import 'package:oboje_app/features/calendar/presentation/bloc/add_event_cubit.dart'
    as _i602;
import 'package:oboje_app/features/calendar/presentation/bloc/calendar_cubit.dart'
    as _i779;
import 'package:oboje_app/features/calendar/presentation/bloc/device_calendar_cubit.dart'
    as _i23;
import 'package:oboje_app/features/calendar/presentation/bloc/event_detail_cubit.dart'
    as _i613;
import 'package:oboje_app/features/calendar/presentation/bloc/phone_export_cubit.dart'
    as _i355;
import 'package:oboje_app/features/calendar/presentation/phone_deletion_toasts.dart'
    as _i798;
import 'package:oboje_app/features/calendar/presentation/selected_calendar_day.dart'
    as _i128;
import 'package:oboje_app/features/checkin/data/drift_week_inputs_source.dart'
    as _i523;
import 'package:oboje_app/features/checkin/data/weekly_checkin_scheduler.dart'
    as _i102;
import 'package:oboje_app/features/checkin/domain/week_inputs_source.dart'
    as _i607;
import 'package:oboje_app/features/checkin/presentation/bloc/checkin_cubit.dart'
    as _i954;
import 'package:oboje_app/features/finance/data/category_budget_watcher.dart'
    as _i596;
import 'package:oboje_app/features/finance/data/export_transactions_service.dart'
    as _i445;
import 'package:oboje_app/features/finance/data/purchase_to_expense_bridge.dart'
    as _i309;
import 'package:oboje_app/features/finance/data/recurring_materializer.dart'
    as _i652;
import 'package:oboje_app/features/finance/data/repositories/drift_finance_repository.dart'
    as _i60;
import 'package:oboje_app/features/finance/domain/entities/category.dart'
    as _i103;
import 'package:oboje_app/features/finance/domain/goal_celebration_gate.dart'
    as _i1023;
import 'package:oboje_app/features/finance/domain/repositories/finance_repository.dart'
    as _i952;
import 'package:oboje_app/features/finance/domain/usecases/add_category_use_case.dart'
    as _i635;
import 'package:oboje_app/features/finance/domain/usecases/add_rule_use_case.dart'
    as _i838;
import 'package:oboje_app/features/finance/domain/usecases/add_transaction_use_case.dart'
    as _i552;
import 'package:oboje_app/features/finance/domain/usecases/count_goals_use_case.dart'
    as _i383;
import 'package:oboje_app/features/finance/domain/usecases/create_fund_use_case.dart'
    as _i42;
import 'package:oboje_app/features/finance/domain/usecases/delete_category_use_case.dart'
    as _i491;
import 'package:oboje_app/features/finance/domain/usecases/delete_fund_use_case.dart'
    as _i1042;
import 'package:oboje_app/features/finance/domain/usecases/delete_rule_use_case.dart'
    as _i203;
import 'package:oboje_app/features/finance/domain/usecases/delete_transaction_use_case.dart'
    as _i758;
import 'package:oboje_app/features/finance/domain/usecases/rename_category_use_case.dart'
    as _i298;
import 'package:oboje_app/features/finance/domain/usecases/set_category_budget_use_case.dart'
    as _i706;
import 'package:oboje_app/features/finance/domain/usecases/set_rule_active_use_case.dart'
    as _i642;
import 'package:oboje_app/features/finance/domain/usecases/update_fund_use_case.dart'
    as _i925;
import 'package:oboje_app/features/finance/domain/usecases/update_rule_use_case.dart'
    as _i22;
import 'package:oboje_app/features/finance/domain/usecases/update_transaction_use_case.dart'
    as _i116;
import 'package:oboje_app/features/finance/domain/usecases/watch_categories_use_case.dart'
    as _i76;
import 'package:oboje_app/features/finance/domain/usecases/watch_fund_use_case.dart'
    as _i830;
import 'package:oboje_app/features/finance/domain/usecases/watch_funds_use_case.dart'
    as _i31;
import 'package:oboje_app/features/finance/domain/usecases/watch_month_summary_use_case.dart'
    as _i762;
import 'package:oboje_app/features/finance/domain/usecases/watch_month_transactions_use_case.dart'
    as _i777;
import 'package:oboje_app/features/finance/domain/usecases/watch_monthly_totals_use_case.dart'
    as _i575;
import 'package:oboje_app/features/finance/domain/usecases/watch_rules_use_case.dart'
    as _i501;
import 'package:oboje_app/features/finance/domain/usecases/watch_transactions_use_case.dart'
    as _i127;
import 'package:oboje_app/features/finance/presentation/bloc/add_transaction_cubit.dart'
    as _i826;
import 'package:oboje_app/features/finance/presentation/bloc/add_transaction_prefill.dart'
    as _i163;
import 'package:oboje_app/features/finance/presentation/bloc/categories_cubit.dart'
    as _i805;
import 'package:oboje_app/features/finance/presentation/bloc/category_budgets_cubit.dart'
    as _i740;
import 'package:oboje_app/features/finance/presentation/bloc/edit_category_budget_cubit.dart'
    as _i992;
import 'package:oboje_app/features/finance/presentation/bloc/edit_monthly_budget_cubit.dart'
    as _i326;
import 'package:oboje_app/features/finance/presentation/bloc/finance_cubit.dart'
    as _i229;
import 'package:oboje_app/features/finance/presentation/bloc/fund_detail_cubit.dart'
    as _i337;
import 'package:oboje_app/features/finance/presentation/bloc/monthly_budget_cubit.dart'
    as _i120;
import 'package:oboje_app/features/finance/presentation/bloc/recurring_cubit.dart'
    as _i846;
import 'package:oboje_app/features/finance/presentation/bloc/recurring_glance_cubit.dart'
    as _i557;
import 'package:oboje_app/features/finance/presentation/bloc/spending_overview_cubit.dart'
    as _i1055;
import 'package:oboje_app/features/finance/presentation/bloc/spending_trends_cubit.dart'
    as _i364;
import 'package:oboje_app/features/home/data/drift_partner_activity_repository.dart'
    as _i905;
import 'package:oboje_app/features/home/domain/repositories/partner_activity_repository.dart'
    as _i946;
import 'package:oboje_app/features/home/domain/usecases/watch_partner_activity_use_case.dart'
    as _i541;
import 'package:oboje_app/features/home/presentation/bloc/home_cubit.dart'
    as _i75;
import 'package:oboje_app/features/lists/data/repositories/drift_lists_repository.dart'
    as _i659;
import 'package:oboje_app/features/lists/domain/repositories/lists_repository.dart'
    as _i680;
import 'package:oboje_app/features/lists/domain/usecases/add_item_use_case.dart'
    as _i195;
import 'package:oboje_app/features/lists/domain/usecases/create_list_use_case.dart'
    as _i83;
import 'package:oboje_app/features/lists/domain/usecases/delete_item_use_case.dart'
    as _i471;
import 'package:oboje_app/features/lists/domain/usecases/delete_list_use_case.dart'
    as _i716;
import 'package:oboje_app/features/lists/domain/usecases/get_item_history_use_case.dart'
    as _i302;
import 'package:oboje_app/features/lists/domain/usecases/mark_purchased_use_case.dart'
    as _i553;
import 'package:oboje_app/features/lists/domain/usecases/rename_list_use_case.dart'
    as _i678;
import 'package:oboje_app/features/lists/domain/usecases/reorder_items_use_case.dart'
    as _i183;
import 'package:oboje_app/features/lists/domain/usecases/reorder_lists_use_case.dart'
    as _i686;
import 'package:oboje_app/features/lists/domain/usecases/set_checked_use_case.dart'
    as _i893;
import 'package:oboje_app/features/lists/domain/usecases/set_list_budget_use_case.dart'
    as _i331;
import 'package:oboje_app/features/lists/domain/usecases/update_item_use_case.dart'
    as _i651;
import 'package:oboje_app/features/lists/domain/usecases/watch_item_use_case.dart'
    as _i898;
import 'package:oboje_app/features/lists/domain/usecases/watch_items_use_case.dart'
    as _i216;
import 'package:oboje_app/features/lists/domain/usecases/watch_list_use_case.dart'
    as _i370;
import 'package:oboje_app/features/lists/domain/usecases/watch_lists_use_case.dart'
    as _i251;
import 'package:oboje_app/features/lists/presentation/bloc/item_detail_cubit.dart'
    as _i382;
import 'package:oboje_app/features/lists/presentation/bloc/item_suggestions_cubit.dart'
    as _i859;
import 'package:oboje_app/features/lists/presentation/bloc/list_detail_cubit.dart'
    as _i801;
import 'package:oboje_app/features/lists/presentation/bloc/lists_cubit.dart'
    as _i422;
import 'package:oboje_app/features/lists/presentation/bloc/quick_add_item_cubit.dart'
    as _i1017;
import 'package:oboje_app/features/onboarding/domain/first_run_gate.dart'
    as _i855;
import 'package:oboje_app/features/pairing/data/repositories/supabase_partnership_repository.dart'
    as _i811;
import 'package:oboje_app/features/pairing/data/solo_space_service.dart'
    as _i175;
import 'package:oboje_app/features/pairing/domain/repositories/partnership_repository.dart'
    as _i160;
import 'package:oboje_app/features/pairing/domain/usecases/disconnect_partnership_use_case.dart'
    as _i708;
import 'package:oboje_app/features/pairing/domain/usecases/join_partnership_use_case.dart'
    as _i64;
import 'package:oboje_app/features/pairing/domain/usecases/set_partnership_currency_use_case.dart'
    as _i773;
import 'package:oboje_app/features/pairing/domain/usecases/set_partnership_monthly_budget_use_case.dart'
    as _i342;
import 'package:oboje_app/features/pairing/presentation/bloc/pairing_cubit.dart'
    as _i922;
import 'package:oboje_app/features/profile/data/avatar_directory.dart' as _i99;
import 'package:oboje_app/features/profile/data/avatar_image_loader.dart'
    as _i330;
import 'package:oboje_app/features/profile/data/avatar_photo_source.dart'
    as _i411;
import 'package:oboje_app/features/profile/data/avatar_storage.dart' as _i55;
import 'package:oboje_app/features/profile/data/avatar_uploader.dart' as _i661;
import 'package:oboje_app/features/profile/data/remote_photo_fetcher.dart'
    as _i482;
import 'package:oboje_app/features/profile/data/repositories/supabase_profile_repository.dart'
    as _i24;
import 'package:oboje_app/features/profile/data/supabase_avatar_storage.dart'
    as _i569;
import 'package:oboje_app/features/profile/domain/repositories/profile_repository.dart'
    as _i222;
import 'package:oboje_app/features/profile/presentation/bloc/profile_photo_cubit.dart'
    as _i809;
import 'package:oboje_app/features/profile/presentation/bloc/profile_setup_cubit.dart'
    as _i145;
import 'package:oboje_app/features/push/data/firebase_push_gateway.dart'
    as _i448;
import 'package:oboje_app/features/push/data/push_coordinator.dart' as _i649;
import 'package:oboje_app/features/push/data/push_registrar.dart' as _i996;
import 'package:oboje_app/features/push/data/supabase_device_token_repository.dart'
    as _i800;
import 'package:oboje_app/features/push/data/supabase_notification_prefs_repository.dart'
    as _i135;
import 'package:oboje_app/features/push/domain/device_token_repository.dart'
    as _i836;
import 'package:oboje_app/features/push/domain/notification_prefs_repository.dart'
    as _i623;
import 'package:oboje_app/features/push/domain/push_gateway.dart' as _i595;
import 'package:oboje_app/features/push/domain/push_ui.dart' as _i780;
import 'package:oboje_app/features/push/presentation/bloc/notification_prefs_cubit.dart'
    as _i1050;
import 'package:oboje_app/features/push/presentation/root_push_ui.dart'
    as _i288;
import 'package:oboje_app/features/recap/data/drift_recap_repository.dart'
    as _i228;
import 'package:oboje_app/features/recap/domain/recap_gate.dart' as _i315;
import 'package:oboje_app/features/recap/domain/recap_repository.dart' as _i558;
import 'package:oboje_app/features/recap/presentation/bloc/recap_card_cubit.dart'
    as _i1026;
import 'package:oboje_app/features/receipts/data/repositories/drift_receipts_repository.dart'
    as _i25;
import 'package:oboje_app/features/receipts/data/warranty_reminder_scheduler.dart'
    as _i168;
import 'package:oboje_app/features/receipts/domain/repositories/receipts_repository.dart'
    as _i359;
import 'package:oboje_app/features/receipts/presentation/bloc/receipts_cubit.dart'
    as _i369;
import 'package:oboje_app/features/scan/data/channel_text_recognizer.dart'
    as _i1066;
import 'package:oboje_app/features/scan/data/scan_feedback_recorder.dart'
    as _i333;
import 'package:oboje_app/features/scan/data/supabase_scan_feedback_repository.dart'
    as _i1014;
import 'package:oboje_app/features/scan/domain/scan_feedback_repository.dart'
    as _i658;
import 'package:oboje_app/features/scan/domain/text_recognizer.dart' as _i795;
import 'package:oboje_app/features/scan/presentation/bloc/scan_list_cubit.dart'
    as _i52;
import 'package:oboje_app/features/session/data/guest_space_service.dart'
    as _i368;
import 'package:oboje_app/features/session/presentation/bloc/session_cubit.dart'
    as _i350;
import 'package:oboje_app/features/session/presentation/partner_joined_announcer.dart'
    as _i857;
import 'package:oboje_app/features/settings/presentation/bloc/change_currency_cubit.dart'
    as _i660;
import 'package:oboje_app/features/settings/presentation/bloc/delete_account_cubit.dart'
    as _i1044;
import 'package:oboje_app/features/settings/presentation/bloc/sign_out_cubit.dart'
    as _i793;
import 'package:oboje_app/features/shortcuts/data/deep_link_service.dart'
    as _i615;
import 'package:oboje_app/features/shortcuts/data/quick_actions_gateway.dart'
    as _i481;
import 'package:oboje_app/features/shortcuts/data/quick_actions_service.dart'
    as _i687;
import 'package:oboje_app/features/shortcuts/domain/app_action_dispatcher.dart'
    as _i35;
import 'package:oboje_app/features/shortcuts/domain/app_action_ui.dart'
    as _i274;
import 'package:oboje_app/features/shortcuts/presentation/root_app_action_ui.dart'
    as _i783;
import 'package:oboje_app/features/thanks/data/drift_thanks_repository.dart'
    as _i446;
import 'package:oboje_app/features/thanks/domain/thanks_repository.dart'
    as _i763;
import 'package:oboje_app/features/thanks/presentation/bloc/thanks_cubit.dart'
    as _i84;
import 'package:oboje_app/features/whats_new/domain/whats_new_gate.dart'
    as _i467;
import 'package:oboje_app/features/widgets/data/home_widget_sync_service.dart'
    as _i514;
import 'package:oboje_app/features/widgets/data/home_widget_writer.dart'
    as _i888;
import 'package:supabase_flutter/supabase_flutter.dart' as _i454;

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
    gh.lazySingleton<_i34.Clock>(() => registerModule.clock);
    gh.lazySingleton<_i888.HomeWidgetWriter>(
      () => registerModule.homeWidgetWriter,
    );
    gh.lazySingleton<_i454.SupabaseClient>(() => registerModule.supabase);
    gh.lazySingleton<_i283.AppEventBus>(() => _i283.AppEventBus());
    gh.lazySingleton<_i548.StoreEntitlement>(() => _i548.StoreEntitlement());
    gh.lazySingleton<_i372.RootNavigator>(() => _i372.RootNavigator());
    gh.lazySingleton<_i606.CurrentPartnership>(
      () => _i606.CurrentPartnership(),
    );
    gh.lazySingleton<_i365.LastUsedList>(() => _i365.LastUsedList());
    gh.lazySingleton<_i1041.AttachmentFiles>(() => _i1041.AttachmentFiles());
    gh.lazySingleton<_i128.SelectedCalendarDayStore>(
      () => _i128.SelectedCalendarDayStore(),
    );
    gh.lazySingleton<_i160.PartnershipRepository>(
      () => _i284.FakePartnershipRepository(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i481.QuickActionsGateway>(
      () => _i481.PluginQuickActionsGateway(),
    );
    gh.lazySingleton<_i965.DeviceCalendarPrefsStore>(
      () => _i1030.FakeDeviceCalendarPrefsStore(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i21.NotificationGateway>(
      () => _i70.FakeNotificationGateway(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i223.LinkOpener>(() => _i223.UrlLauncherLinkOpener());
    gh.lazySingleton<_i299.InstallReferrerReader>(
      () => _i924.FakeInstallReferrerReader(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i615.DeepLinkSource>(
      () => _i615.AppLinksDeepLinkSource(),
    );
    gh.lazySingleton<_i623.NotificationPrefsRepository>(
      () => _i182.FakeNotificationPrefsRepository(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i1059.PlusSyncApi>(
      () => _i1059.SupabasePlusSyncApi(gh<_i454.SupabaseClient>()),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i795.TextRecognizer>(
      () => _i533.FakeTextRecognizer(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i55.AvatarStorage>(
      () => _i569.SupabaseAvatarStorage(gh<_i454.SupabaseClient>()),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i658.ScanFeedbackRepository>(
      () => _i332.FakeScanFeedbackRepository(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i394.ReviewPromptStore>(
      () => _i1072.FakeReviewPromptStore(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i871.FileSharer>(
      () => _i53.FakeFileSharer(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i306.AppleAuthApi>(
      () => _i306.NoopAppleAuthApi(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i291.CheckinPrefsStore>(
      () => _i536.FakeCheckinPrefsStore(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i797.LocaleStore>(
      () => _i490.FakeLocaleStore(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i1058.AttachmentStorage>(
      () => _i834.SupabaseAttachmentStorage(gh<_i454.SupabaseClient>()),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i792.DeviceCalendarSource>(
      () => _i496.FakeDeviceCalendarSource(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i482.RemotePhotoFetcher>(
      () => _i71.FakeRemotePhotoFetcher(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i784.BudgetAlertPrefsStore>(
      () => _i72.FakeBudgetAlertPrefsStore(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i991.RemoteStore>(
      () => _i734.FakeRemoteStore(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i1058.AttachmentStorage>(
      () => _i534.FakeAttachmentStorage(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i161.AuthRepository>(
      () => _i442.FakeAuthRepository(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i101.PhotoPicker>(
      () => _i285.FakePhotoPicker(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i55.AvatarStorage>(
      () => _i1043.FakeAvatarStorage(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i438.ReviewRequester>(
      () => _i982.FakeReviewRequester(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i222.ProfileRepository>(
      () => _i529.FakeProfileRepository(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i991.RemoteStore>(
      () => _i629.SupabaseRemoteStore(gh<_i454.SupabaseClient>()),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i694.InstallAttributionStore>(
      () => _i924.FakeInstallAttributionStore(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i938.LastSeenVersionStore>(
      () => _i290.FakeLastSeenVersionStore(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i565.InviteSharer>(() => _i565.SharePlusInviteSharer());
    gh.lazySingleton<_i623.NotificationPrefsRepository>(
      () =>
          _i135.SupabaseNotificationPrefsRepository(gh<_i454.SupabaseClient>()),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i1059.PlusSyncApi>(
      () => _i1059.NoopPlusSyncApi(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i574.PurchaseService>(
      () => _i450.NoopPurchaseService(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i306.AppleAuthApi>(
      () => _i306.SupabaseAppleAuthApi(gh<_i454.SupabaseClient>()),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i233.ThemeModeStore>(
      () => _i889.FakeThemeModeStore(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i504.HintStore>(
      () => _i215.FakeHintStore(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i445.ExportDirectory>(
      () => _i144.FakeExportDirectory(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i5.HapticsStore>(
      () => _i747.FakeHapticsStore(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i595.PushGateway>(
      () => _i389.FakePushGateway(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i674.AppDatabase>(
      () => registerModule.testDb,
      registerFor: {_test},
    );
    gh.lazySingleton<_i836.DeviceTokenRepository>(
      () => _i300.FakeDeviceTokenRepository(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i836.DeviceTokenRepository>(
      () => _i800.SupabaseDeviceTokenRepository(gh<_i454.SupabaseClient>()),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i694.InstallAttributionStore>(
      () => _i694.FileInstallAttributionStore(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i624.RevenueCatClient>(
      () => _i480.PluginRevenueCatClient(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i938.LastSeenVersionStore>(
      () => _i938.FileLastSeenVersionStore(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i595.PushGateway>(
      () => _i448.FirebasePushGateway(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i792.DeviceCalendarSource>(
      () => _i524.PluginDeviceCalendarSource(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i5.HapticsStore>(
      () => _i5.FileHapticsStore(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i291.CheckinPrefsStore>(
      () => _i291.FileCheckinPrefsStore(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i330.AvatarImageLoader>(
      () => _i330.AvatarImageLoader(gh<_i55.AvatarStorage>()),
    );
    gh.lazySingleton<_i661.AvatarUploader>(
      () => _i661.AvatarUploader(gh<_i55.AvatarStorage>()),
    );
    gh.lazySingleton<_i658.ScanFeedbackRepository>(
      () => _i1014.SupabaseScanFeedbackRepository(
        gh<_i454.SupabaseClient>(),
        gh<_i606.CurrentPartnership>(),
      ),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i101.PhotoPicker>(
      () => _i101.ImagePickerPhotoPicker(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i674.AppDatabase>(
      () => registerModule.db,
      registerFor: {_prod},
    );
    gh.lazySingleton<_i394.ReviewPromptStore>(
      () => _i394.FileReviewPromptStore(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i482.RemotePhotoFetcher>(
      () => _i482.HttpRemotePhotoFetcher(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i233.ThemeModeStore>(
      () => _i233.FileThemeModeStore(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i763.ThanksRepository>(
      () => _i446.DriftThanksRepository(
        gh<_i674.AppDatabase>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i34.Clock>(),
      ),
    );
    gh.lazySingleton<_i224.AppRouter>(
      () => registerModule.router(gh<_i372.RootNavigator>()),
    );
    gh.lazySingleton<_i411.AvatarPhotoSource>(
      () => _i411.AvatarPhotoSource(
        gh<_i101.PhotoPicker>(),
        gh<_i482.RemotePhotoFetcher>(),
      ),
    );
    gh.lazySingleton<_i21.NotificationGateway>(
      () => _i573.LocalNotificationGateway(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i299.InstallReferrerReader>(
      () => _i299.PlayInstallReferrerReader(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i504.HintStore>(
      () => _i504.FileHintStore(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i951.SyncEngine>(
      () => _i951.SyncEngine(
        gh<_i674.AppDatabase>(),
        gh<_i991.RemoteStore>(),
        gh<_i34.Clock>(),
      ),
    );
    gh.lazySingleton<_i926.PlusAccess>(
      () => _i926.PlusAccess(
        gh<_i606.CurrentPartnership>(),
        gh<_i34.Clock>(),
        gh<_i548.StoreEntitlement>(),
      ),
    );
    gh.lazySingleton<_i952.FinanceRepository>(
      () => _i60.DriftFinanceRepository(
        gh<_i674.AppDatabase>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i34.Clock>(),
      ),
    );
    gh.lazySingleton<_i871.FileSharer>(
      () => _i871.SharePlusFileSharer(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i438.ReviewRequester>(
      () => _i438.InAppReviewRequester(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i965.DeviceCalendarPrefsStore>(
      () => _i965.FileDeviceCalendarPrefsStore(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i558.RecapRepository>(
      () => _i228.DriftRecapRepository(
        gh<_i674.AppDatabase>(),
        gh<_i606.CurrentPartnership>(),
      ),
    );
    gh.lazySingleton<_i784.BudgetAlertPrefsStore>(
      () => _i784.FileBudgetAlertPrefsStore(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i797.LocaleStore>(
      () => _i797.FileLocaleStore(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i99.AvatarDirectory>(
      () => _i99.AvatarDirectory(
        gh<_i674.AppDatabase>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i330.AvatarImageLoader>(),
      ),
    );
    gh.lazySingleton<_i818.EventsRepository>(
      () => _i944.DriftEventsRepository(
        gh<_i674.AppDatabase>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i34.Clock>(),
      ),
    );
    gh.lazySingleton<_i274.AppActionUi>(
      () => _i783.RootAppActionUi(
        gh<_i372.RootNavigator>(),
        gh<_i224.AppRouter>(),
        gh<_i926.PlusAccess>(),
      ),
    );
    gh.lazySingleton<_i795.TextRecognizer>(
      () => _i1066.ChannelTextRecognizer(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i445.ExportDirectory>(
      () => _i445.TempExportDirectory(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i160.PartnershipRepository>(
      () => _i811.SupabasePartnershipRepository(
        gh<_i454.SupabaseClient>(),
        gh<_i674.AppDatabase>(),
      ),
      registerFor: {_prod},
    );
    gh.factory<_i708.DisconnectPartnershipUseCase>(
      () =>
          _i708.DisconnectPartnershipUseCase(gh<_i160.PartnershipRepository>()),
    );
    gh.factory<_i64.JoinPartnershipUseCase>(
      () => _i64.JoinPartnershipUseCase(gh<_i160.PartnershipRepository>()),
    );
    gh.factory<_i244.AddEventUseCase>(
      () => _i244.AddEventUseCase(gh<_i818.EventsRepository>()),
    );
    gh.factory<_i150.DeleteEventUseCase>(
      () => _i150.DeleteEventUseCase(gh<_i818.EventsRepository>()),
    );
    gh.factory<_i73.SetPinnedUseCase>(
      () => _i73.SetPinnedUseCase(gh<_i818.EventsRepository>()),
    );
    gh.factory<_i714.UpdateEventUseCase>(
      () => _i714.UpdateEventUseCase(gh<_i818.EventsRepository>()),
    );
    gh.factory<_i74.WatchAllEventsUseCase>(
      () => _i74.WatchAllEventsUseCase(gh<_i818.EventsRepository>()),
    );
    gh.factory<_i880.WatchEventUseCase>(
      () => _i880.WatchEventUseCase(gh<_i818.EventsRepository>()),
    );
    gh.factory<_i822.WatchPastEventsUseCase>(
      () => _i822.WatchPastEventsUseCase(gh<_i818.EventsRepository>()),
    );
    gh.factory<_i26.WatchPinnedEventsUseCase>(
      () => _i26.WatchPinnedEventsUseCase(gh<_i818.EventsRepository>()),
    );
    gh.factory<_i778.WatchUpcomingEventsUseCase>(
      () => _i778.WatchUpcomingEventsUseCase(gh<_i818.EventsRepository>()),
    );
    gh.lazySingleton<_i333.ScanFeedbackRecorder>(
      () => _i333.ScanFeedbackRecorder(gh<_i658.ScanFeedbackRepository>()),
    );
    gh.factory<_i467.WhatsNewGate>(
      () => _i467.WhatsNewGate(
        gh<_i938.LastSeenVersionStore>(),
        gh<_i504.HintStore>(),
        gh<_i606.CurrentPartnership>(),
      ),
    );
    gh.lazySingleton<_i175.SoloSpaceService>(
      () => _i175.SoloSpaceService(
        gh<_i674.AppDatabase>(),
        gh<_i951.SyncEngine>(),
        gh<_i606.CurrentPartnership>(),
      ),
    );
    gh.lazySingleton<_i7.ThemeModeCubit>(
      () => _i7.ThemeModeCubit(gh<_i233.ThemeModeStore>()),
    );
    gh.lazySingleton<_i680.ListsRepository>(
      () => _i659.DriftListsRepository(
        gh<_i674.AppDatabase>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i34.Clock>(),
        gh<_i283.AppEventBus>(),
      ),
    );
    gh.lazySingleton<_i222.ProfileRepository>(
      () => _i24.SupabaseProfileRepository(
        gh<_i454.SupabaseClient>(),
        gh<_i674.AppDatabase>(),
        gh<_i661.AvatarUploader>(),
      ),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i322.PhoneCalendarLinkStore>(
      () => _i322.PhoneCalendarLinkStore(gh<_i674.AppDatabase>()),
    );
    gh.lazySingleton<_i857.PartnerJoinedAnnouncer>(
      () => _i857.PartnerJoinedAnnouncer(
        gh<_i372.RootNavigator>(),
        gh<_i674.AppDatabase>(),
      ),
    );
    gh.lazySingleton<_i354.InstallAttribution>(
      () => _i354.InstallAttribution(
        gh<_i694.InstallAttributionStore>(),
        gh<_i299.InstallReferrerReader>(),
      ),
    );
    gh.lazySingleton<_i281.InitialPullSignal>(
      () => _i281.DriftInitialPullSignal(gh<_i674.AppDatabase>()),
    );
    gh.factoryParam<_i602.AddEventCubit, _i675.Event?, DateTime?>(
      (editing, initialDay) => _i602.AddEventCubit(
        editing,
        initialDay,
        gh<_i244.AddEventUseCase>(),
        gh<_i714.UpdateEventUseCase>(),
        gh<_i150.DeleteEventUseCase>(),
        gh<_i34.Clock>(),
      ),
    );
    gh.lazySingleton<_i23.DeviceCalendarCubit>(
      () => _i23.DeviceCalendarCubit(
        gh<_i792.DeviceCalendarSource>(),
        gh<_i965.DeviceCalendarPrefsStore>(),
      ),
    );
    gh.lazySingleton<_i709.HapticsCubit>(
      () => _i709.HapticsCubit(gh<_i5.HapticsStore>()),
    );
    gh.lazySingleton<_i662.PhoneCalendarSyncService>(
      () => _i662.PhoneCalendarSyncService(
        gh<_i792.DeviceCalendarSource>(),
        gh<_i965.DeviceCalendarPrefsStore>(),
        gh<_i322.PhoneCalendarLinkStore>(),
        gh<_i818.EventsRepository>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i926.PlusAccess>(),
        gh<_i34.Clock>(),
      ),
    );
    gh.lazySingleton<_i946.PartnerActivityRepository>(
      () => _i905.DriftPartnerActivityRepository(
        gh<_i674.AppDatabase>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i763.ThanksRepository>(),
      ),
    );
    gh.lazySingleton<_i309.PurchaseToExpenseBridge>(
      () => _i309.PurchaseToExpenseBridge(
        gh<_i283.AppEventBus>(),
        gh<_i372.RootNavigator>(),
        gh<_i680.ListsRepository>(),
      ),
    );
    gh.factory<_i541.WatchPartnerActivityUseCase>(
      () => _i541.WatchPartnerActivityUseCase(
        gh<_i946.PartnerActivityRepository>(),
        gh<_i34.Clock>(),
      ),
    );
    gh.lazySingleton<_i48.ReviewPrompter>(
      () => _i48.ReviewPrompter(
        gh<_i394.ReviewPromptStore>(),
        gh<_i438.ReviewRequester>(),
        gh<_i606.CurrentPartnership>(),
      ),
    );
    gh.lazySingleton<_i368.GuestSpaceService>(
      () => _i368.GuestSpaceService(
        gh<_i674.AppDatabase>(),
        gh<_i991.RemoteStore>(),
        gh<_i504.HintStore>(),
        gh<_i34.Clock>(),
      ),
    );
    gh.lazySingleton<_i210.AttachmentUploader>(
      () => _i210.AttachmentUploader(
        gh<_i674.AppDatabase>(),
        gh<_i1058.AttachmentStorage>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i34.Clock>(),
      ),
    );
    gh.factory<_i779.CalendarCubit>(
      () => _i779.CalendarCubit(
        gh<_i74.WatchAllEventsUseCase>(),
        gh<_i822.WatchPastEventsUseCase>(),
        gh<_i150.DeleteEventUseCase>(),
        gh<_i73.SetPinnedUseCase>(),
        gh<_i34.Clock>(),
        gh<_i23.DeviceCalendarCubit>(),
        gh<_i792.DeviceCalendarSource>(),
        gh<_i128.SelectedCalendarDayStore>(),
        gh<_i322.PhoneCalendarLinkStore>(),
        gh<_i606.CurrentPartnership>(),
      ),
    );
    gh.factory<_i773.SetPartnershipCurrencyUseCase>(
      () => _i773.SetPartnershipCurrencyUseCase(
        gh<_i160.PartnershipRepository>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i368.GuestSpaceService>(),
      ),
    );
    gh.factory<_i342.SetPartnershipMonthlyBudgetUseCase>(
      () => _i342.SetPartnershipMonthlyBudgetUseCase(
        gh<_i160.PartnershipRepository>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i368.GuestSpaceService>(),
      ),
    );
    gh.lazySingleton<_i612.ReminderScheduler>(
      () => _i612.ReminderScheduler(
        gh<_i818.EventsRepository>(),
        gh<_i21.NotificationGateway>(),
        gh<_i34.Clock>(),
      ),
    );
    gh.factory<_i355.PhoneExportCubit>(
      () => _i355.PhoneExportCubit(
        gh<_i662.PhoneCalendarSyncService>(),
        gh<_i792.DeviceCalendarSource>(),
        gh<_i23.DeviceCalendarCubit>(),
      ),
    );
    gh.factory<_i84.ThanksCubit>(
      () => _i84.ThanksCubit(gh<_i763.ThanksRepository>()),
    );
    gh.factory<_i195.AddItemUseCase>(
      () => _i195.AddItemUseCase(gh<_i680.ListsRepository>()),
    );
    gh.factory<_i83.CreateListUseCase>(
      () => _i83.CreateListUseCase(gh<_i680.ListsRepository>()),
    );
    gh.factory<_i471.DeleteItemUseCase>(
      () => _i471.DeleteItemUseCase(gh<_i680.ListsRepository>()),
    );
    gh.factory<_i716.DeleteListUseCase>(
      () => _i716.DeleteListUseCase(gh<_i680.ListsRepository>()),
    );
    gh.factory<_i302.GetItemHistoryUseCase>(
      () => _i302.GetItemHistoryUseCase(gh<_i680.ListsRepository>()),
    );
    gh.factory<_i553.MarkPurchasedUseCase>(
      () => _i553.MarkPurchasedUseCase(gh<_i680.ListsRepository>()),
    );
    gh.factory<_i678.RenameListUseCase>(
      () => _i678.RenameListUseCase(gh<_i680.ListsRepository>()),
    );
    gh.factory<_i183.ReorderItemsUseCase>(
      () => _i183.ReorderItemsUseCase(gh<_i680.ListsRepository>()),
    );
    gh.factory<_i686.ReorderListsUseCase>(
      () => _i686.ReorderListsUseCase(gh<_i680.ListsRepository>()),
    );
    gh.factory<_i893.SetCheckedUseCase>(
      () => _i893.SetCheckedUseCase(gh<_i680.ListsRepository>()),
    );
    gh.factory<_i331.SetListBudgetUseCase>(
      () => _i331.SetListBudgetUseCase(gh<_i680.ListsRepository>()),
    );
    gh.factory<_i651.UpdateItemUseCase>(
      () => _i651.UpdateItemUseCase(gh<_i680.ListsRepository>()),
    );
    gh.factory<_i898.WatchItemUseCase>(
      () => _i898.WatchItemUseCase(gh<_i680.ListsRepository>()),
    );
    gh.factory<_i216.WatchItemsUseCase>(
      () => _i216.WatchItemsUseCase(gh<_i680.ListsRepository>()),
    );
    gh.factory<_i370.WatchListUseCase>(
      () => _i370.WatchListUseCase(gh<_i680.ListsRepository>()),
    );
    gh.factory<_i251.WatchListsUseCase>(
      () => _i251.WatchListsUseCase(gh<_i680.ListsRepository>()),
    );
    gh.lazySingleton<_i303.LocaleCubit>(
      () => _i303.LocaleCubit(gh<_i797.LocaleStore>()),
    );
    gh.lazySingleton<_i359.ReceiptsRepository>(
      () => _i25.DriftReceiptsRepository(
        gh<_i674.AppDatabase>(),
        gh<_i606.CurrentPartnership>(),
      ),
    );
    gh.lazySingleton<_i886.AttachmentsRepository>(
      () => _i914.DriftAttachmentsRepository(
        gh<_i674.AppDatabase>(),
        gh<_i1041.AttachmentFiles>(),
        gh<_i101.PhotoPicker>(),
        gh<_i1058.AttachmentStorage>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i34.Clock>(),
      ),
    );
    gh.factory<_i922.PairingCubit>(
      () => _i922.PairingCubit(
        gh<_i160.PartnershipRepository>(),
        gh<_i64.JoinPartnershipUseCase>(),
        gh<_i175.SoloSpaceService>(),
        gh<_i34.Clock>(),
      ),
    );
    gh.lazySingleton<_i652.RecurringMaterializer>(
      () => _i652.RecurringMaterializer(
        gh<_i952.FinanceRepository>(),
        gh<_i34.Clock>(),
      ),
    );
    gh.factory<_i364.SpendingTrendsCubit>(
      () => _i364.SpendingTrendsCubit(
        gh<_i952.FinanceRepository>(),
        gh<_i34.Clock>(),
      ),
    );
    gh.factory<_i635.AddCategoryUseCase>(
      () => _i635.AddCategoryUseCase(gh<_i952.FinanceRepository>()),
    );
    gh.factory<_i838.AddRuleUseCase>(
      () => _i838.AddRuleUseCase(gh<_i952.FinanceRepository>()),
    );
    gh.factory<_i552.AddTransactionUseCase>(
      () => _i552.AddTransactionUseCase(gh<_i952.FinanceRepository>()),
    );
    gh.factory<_i383.CountGoalsUseCase>(
      () => _i383.CountGoalsUseCase(gh<_i952.FinanceRepository>()),
    );
    gh.factory<_i42.CreateFundUseCase>(
      () => _i42.CreateFundUseCase(gh<_i952.FinanceRepository>()),
    );
    gh.factory<_i491.DeleteCategoryUseCase>(
      () => _i491.DeleteCategoryUseCase(gh<_i952.FinanceRepository>()),
    );
    gh.factory<_i1042.DeleteFundUseCase>(
      () => _i1042.DeleteFundUseCase(gh<_i952.FinanceRepository>()),
    );
    gh.factory<_i203.DeleteRuleUseCase>(
      () => _i203.DeleteRuleUseCase(gh<_i952.FinanceRepository>()),
    );
    gh.factory<_i758.DeleteTransactionUseCase>(
      () => _i758.DeleteTransactionUseCase(gh<_i952.FinanceRepository>()),
    );
    gh.factory<_i298.RenameCategoryUseCase>(
      () => _i298.RenameCategoryUseCase(gh<_i952.FinanceRepository>()),
    );
    gh.factory<_i706.SetCategoryBudgetUseCase>(
      () => _i706.SetCategoryBudgetUseCase(gh<_i952.FinanceRepository>()),
    );
    gh.factory<_i642.SetRuleActiveUseCase>(
      () => _i642.SetRuleActiveUseCase(gh<_i952.FinanceRepository>()),
    );
    gh.factory<_i925.UpdateFundUseCase>(
      () => _i925.UpdateFundUseCase(gh<_i952.FinanceRepository>()),
    );
    gh.factory<_i22.UpdateRuleUseCase>(
      () => _i22.UpdateRuleUseCase(gh<_i952.FinanceRepository>()),
    );
    gh.factory<_i116.UpdateTransactionUseCase>(
      () => _i116.UpdateTransactionUseCase(gh<_i952.FinanceRepository>()),
    );
    gh.factory<_i76.WatchCategoriesUseCase>(
      () => _i76.WatchCategoriesUseCase(gh<_i952.FinanceRepository>()),
    );
    gh.factory<_i830.WatchFundUseCase>(
      () => _i830.WatchFundUseCase(gh<_i952.FinanceRepository>()),
    );
    gh.factory<_i31.WatchFundsUseCase>(
      () => _i31.WatchFundsUseCase(gh<_i952.FinanceRepository>()),
    );
    gh.factory<_i762.WatchMonthSummaryUseCase>(
      () => _i762.WatchMonthSummaryUseCase(gh<_i952.FinanceRepository>()),
    );
    gh.factory<_i777.WatchMonthTransactionsUseCase>(
      () => _i777.WatchMonthTransactionsUseCase(gh<_i952.FinanceRepository>()),
    );
    gh.factory<_i575.WatchMonthlyTotalsUseCase>(
      () => _i575.WatchMonthlyTotalsUseCase(gh<_i952.FinanceRepository>()),
    );
    gh.factory<_i501.WatchRulesUseCase>(
      () => _i501.WatchRulesUseCase(gh<_i952.FinanceRepository>()),
    );
    gh.factory<_i127.WatchTransactionsUseCase>(
      () => _i127.WatchTransactionsUseCase(gh<_i952.FinanceRepository>()),
    );
    gh.lazySingleton<_i92.LifecycleSync>(
      () => _i92.LifecycleSync(gh<_i951.SyncEngine>(), gh<_i991.RemoteStore>()),
    );
    gh.factoryParam<_i337.FundDetailCubit, String, dynamic>(
      (fundId, _) => _i337.FundDetailCubit(
        fundId,
        gh<_i830.WatchFundUseCase>(),
        gh<_i127.WatchTransactionsUseCase>(),
        gh<_i1042.DeleteFundUseCase>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i674.AppDatabase>(),
      ),
    );
    gh.factory<_i846.RecurringCubit>(
      () => _i846.RecurringCubit(
        gh<_i501.WatchRulesUseCase>(),
        gh<_i76.WatchCategoriesUseCase>(),
        gh<_i31.WatchFundsUseCase>(),
        gh<_i642.SetRuleActiveUseCase>(),
        gh<_i203.DeleteRuleUseCase>(),
        gh<_i652.RecurringMaterializer>(),
      ),
    );
    gh.lazySingleton<_i445.ExportTransactionsService>(
      () => _i445.ExportTransactionsService(
        gh<_i674.AppDatabase>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i871.FileSharer>(),
        gh<_i445.ExportDirectory>(),
        gh<_i34.Clock>(),
      ),
    );
    gh.lazySingleton<_i607.WeekInputsSource>(
      () => _i523.DriftWeekInputsSource(
        gh<_i674.AppDatabase>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i818.EventsRepository>(),
        gh<_i952.FinanceRepository>(),
      ),
    );
    gh.factory<_i1055.SpendingOverviewCubit>(
      () => _i1055.SpendingOverviewCubit(
        gh<_i777.WatchMonthTransactionsUseCase>(),
        gh<_i76.WatchCategoriesUseCase>(),
        gh<_i34.Clock>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i674.AppDatabase>(),
      ),
    );
    gh.lazySingleton<_i996.PushRegistrar>(
      () => _i996.PushRegistrar(
        gh<_i595.PushGateway>(),
        gh<_i836.DeviceTokenRepository>(),
        gh<_i623.NotificationPrefsRepository>(),
        gh<_i303.LocaleCubit>(),
      ),
    );
    gh.lazySingleton<_i798.PhoneDeletionToasts>(
      () => _i798.PhoneDeletionToasts(
        gh<_i372.RootNavigator>(),
        gh<_i662.PhoneCalendarSyncService>(),
      ),
    );
    gh.factory<_i369.ReceiptsCubit>(
      () => _i369.ReceiptsCubit(
        gh<_i359.ReceiptsRepository>(),
        gh<_i886.AttachmentsRepository>(),
        gh<_i34.Clock>(),
      ),
    );
    gh.factory<_i855.FirstRunGate>(
      () => _i855.FirstRunGate(
        gh<_i504.HintStore>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i251.WatchListsUseCase>(),
        gh<_i74.WatchAllEventsUseCase>(),
        gh<_i127.WatchTransactionsUseCase>(),
      ),
    );
    gh.factoryParam<_i613.EventDetailCubit, String, dynamic>(
      (eventId, _) => _i613.EventDetailCubit(
        eventId,
        gh<_i880.WatchEventUseCase>(),
        gh<_i73.SetPinnedUseCase>(),
        gh<_i150.DeleteEventUseCase>(),
        gh<_i34.Clock>(),
      ),
    );
    gh.factory<_i315.RecapGate>(
      () => _i315.RecapGate(
        gh<_i558.RecapRepository>(),
        gh<_i504.HintStore>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i34.Clock>(),
      ),
    );
    gh.lazySingleton<_i168.WarrantyReminderScheduler>(
      () => _i168.WarrantyReminderScheduler(
        gh<_i674.AppDatabase>(),
        gh<_i21.NotificationGateway>(),
        gh<_i926.PlusAccess>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i303.LocaleCubit>(),
        gh<_i34.Clock>(),
      ),
    );
    gh.factory<_i1023.GoalCelebrationGate>(
      () => _i1023.GoalCelebrationGate(
        gh<_i504.HintStore>(),
        gh<_i31.WatchFundsUseCase>(),
        gh<_i606.CurrentPartnership>(),
      ),
    );
    gh.factory<_i229.FinanceCubit>(
      () => _i229.FinanceCubit(
        gh<_i762.WatchMonthSummaryUseCase>(),
        gh<_i127.WatchTransactionsUseCase>(),
        gh<_i76.WatchCategoriesUseCase>(),
        gh<_i31.WatchFundsUseCase>(),
        gh<_i758.DeleteTransactionUseCase>(),
        gh<_i34.Clock>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i674.AppDatabase>(),
      ),
    );
    gh.factory<_i422.ListsCubit>(
      () => _i422.ListsCubit(
        gh<_i251.WatchListsUseCase>(),
        gh<_i83.CreateListUseCase>(),
        gh<_i716.DeleteListUseCase>(),
        gh<_i686.ReorderListsUseCase>(),
        gh<_i606.CurrentPartnership>(),
      ),
    );
    gh.factory<_i1017.QuickAddItemCubit>(
      () => _i1017.QuickAddItemCubit(
        gh<_i251.WatchListsUseCase>(),
        gh<_i195.AddItemUseCase>(),
        gh<_i365.LastUsedList>(),
      ),
    );
    gh.factory<_i809.ProfilePhotoCubit>(
      () => _i809.ProfilePhotoCubit(
        gh<_i222.ProfileRepository>(),
        gh<_i411.AvatarPhotoSource>(),
      ),
    );
    gh.factory<_i557.RecurringGlanceCubit>(
      () => _i557.RecurringGlanceCubit(
        gh<_i501.WatchRulesUseCase>(),
        gh<_i76.WatchCategoriesUseCase>(),
        gh<_i31.WatchFundsUseCase>(),
      ),
    );
    gh.factory<_i120.MonthlyBudgetCubit>(
      () => _i120.MonthlyBudgetCubit(
        gh<_i777.WatchMonthTransactionsUseCase>(),
        gh<_i76.WatchCategoriesUseCase>(),
        gh<_i34.Clock>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i674.AppDatabase>(),
        gh<_i504.HintStore>(),
      ),
    );
    gh.lazySingleton<_i161.AuthRepository>(
      () => _i591.SupabaseAuthRepository(
        gh<_i454.SupabaseClient>(),
        gh<_i996.PushRegistrar>(),
        gh<_i306.AppleAuthApi>(),
        gh<_i55.AvatarStorage>(),
      ),
      registerFor: {_prod},
    );
    gh.factoryParam<
      _i826.AddTransactionCubit,
      _i163.AddTransactionPrefill?,
      dynamic
    >(
      (prefill, _) => _i826.AddTransactionCubit(
        prefill,
        gh<_i76.WatchCategoriesUseCase>(),
        gh<_i31.WatchFundsUseCase>(),
        gh<_i830.WatchFundUseCase>(),
        gh<_i127.WatchTransactionsUseCase>(),
        gh<_i552.AddTransactionUseCase>(),
        gh<_i116.UpdateTransactionUseCase>(),
        gh<_i758.DeleteTransactionUseCase>(),
        gh<_i34.Clock>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i674.AppDatabase>(),
        gh<_i886.AttachmentsRepository>(),
        gh<_i101.PhotoPicker>(),
        gh<_i795.TextRecognizer>(),
        gh<_i926.PlusAccess>(),
      ),
    );
    gh.factory<_i805.CategoriesCubit>(
      () => _i805.CategoriesCubit(
        gh<_i76.WatchCategoriesUseCase>(),
        gh<_i777.WatchMonthTransactionsUseCase>(),
        gh<_i635.AddCategoryUseCase>(),
        gh<_i298.RenameCategoryUseCase>(),
        gh<_i491.DeleteCategoryUseCase>(),
        gh<_i706.SetCategoryBudgetUseCase>(),
        gh<_i34.Clock>(),
      ),
    );
    gh.factoryParam<_i801.ListDetailCubit, String, dynamic>(
      (listId, _) => _i801.ListDetailCubit(
        listId,
        gh<_i370.WatchListUseCase>(),
        gh<_i216.WatchItemsUseCase>(),
        gh<_i195.AddItemUseCase>(),
        gh<_i893.SetCheckedUseCase>(),
        gh<_i471.DeleteItemUseCase>(),
        gh<_i183.ReorderItemsUseCase>(),
        gh<_i678.RenameListUseCase>(),
        gh<_i716.DeleteListUseCase>(),
        gh<_i674.AppDatabase>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i365.LastUsedList>(),
        gh<_i331.SetListBudgetUseCase>(),
      ),
    );
    gh.factoryParam<_i52.ScanListCubit, String, String?>(
      (listId, listName) => _i52.ScanListCubit(
        listId,
        listName,
        gh<_i795.TextRecognizer>(),
        gh<_i195.AddItemUseCase>(),
        gh<_i365.LastUsedList>(),
      ),
    );
    gh.factory<_i75.HomeCubit>(
      () => _i75.HomeCubit(
        gh<_i251.WatchListsUseCase>(),
        gh<_i762.WatchMonthSummaryUseCase>(),
        gh<_i778.WatchUpcomingEventsUseCase>(),
        gh<_i26.WatchPinnedEventsUseCase>(),
        gh<_i541.WatchPartnerActivityUseCase>(),
        gh<_i34.Clock>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i674.AppDatabase>(),
      ),
    );
    gh.factory<_i740.CategoryBudgetsCubit>(
      () => _i740.CategoryBudgetsCubit(
        gh<_i76.WatchCategoriesUseCase>(),
        gh<_i777.WatchMonthTransactionsUseCase>(),
        gh<_i926.PlusAccess>(),
        gh<_i34.Clock>(),
      ),
    );
    gh.lazySingleton<_i102.WeeklyCheckinScheduler>(
      () => _i102.WeeklyCheckinScheduler(
        gh<_i21.NotificationGateway>(),
        gh<_i291.CheckinPrefsStore>(),
        gh<_i34.Clock>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i303.LocaleCubit>(),
      ),
    );
    gh.factoryParam<_i992.EditCategoryBudgetCubit, _i103.Category, dynamic>(
      (category, _) => _i992.EditCategoryBudgetCubit(
        category,
        gh<_i706.SetCategoryBudgetUseCase>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i784.BudgetAlertPrefsStore>(),
        gh<_i21.NotificationGateway>(),
      ),
    );
    gh.factory<_i1050.NotificationPrefsCubit>(
      () => _i1050.NotificationPrefsCubit(
        gh<_i623.NotificationPrefsRepository>(),
        gh<_i996.PushRegistrar>(),
      ),
    );
    gh.lazySingleton<_i350.SessionCubit>(
      () => _i350.SessionCubit(
        gh<_i161.AuthRepository>(),
        gh<_i222.ProfileRepository>(),
        gh<_i160.PartnershipRepository>(),
        gh<_i951.SyncEngine>(),
        gh<_i674.AppDatabase>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i210.AttachmentUploader>(),
        gh<_i92.LifecycleSync>(),
        gh<_i652.RecurringMaterializer>(),
        gh<_i309.PurchaseToExpenseBridge>(),
        gh<_i612.ReminderScheduler>(),
        gh<_i662.PhoneCalendarSyncService>(),
        gh<_i445.ExportTransactionsService>(),
        gh<_i368.GuestSpaceService>(),
      ),
    );
    gh.factoryParam<_i382.ItemDetailCubit, String, dynamic>(
      (itemId, _) => _i382.ItemDetailCubit(
        itemId,
        gh<_i898.WatchItemUseCase>(),
        gh<_i651.UpdateItemUseCase>(),
        gh<_i553.MarkPurchasedUseCase>(),
        gh<_i886.AttachmentsRepository>(),
        gh<_i674.AppDatabase>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i893.SetCheckedUseCase>(),
        gh<_i471.DeleteItemUseCase>(),
      ),
    );
    gh.lazySingleton<_i574.PurchaseService>(
      () => _i282.RevenueCatPurchaseService(
        gh<_i624.RevenueCatClient>(),
        gh<_i548.StoreEntitlement>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i161.AuthRepository>(),
        gh<_i34.Clock>(),
        gh<_i1059.PlusSyncApi>(),
      ),
      registerFor: {_prod},
    );
    gh.factory<_i859.ItemSuggestionsCubit>(
      () => _i859.ItemSuggestionsCubit(
        gh<_i302.GetItemHistoryUseCase>(),
        gh<_i34.Clock>(),
      ),
    );
    gh.factory<_i1026.RecapCardCubit>(
      () => _i1026.RecapCardCubit(gh<_i315.RecapGate>()),
    );
    gh.lazySingleton<_i514.HomeWidgetSyncService>(
      () => _i514.HomeWidgetSyncService(
        gh<_i350.SessionCubit>(),
        gh<_i888.HomeWidgetWriter>(),
        gh<_i778.WatchUpcomingEventsUseCase>(),
        gh<_i251.WatchListsUseCase>(),
        gh<_i216.WatchItemsUseCase>(),
        gh<_i365.LastUsedList>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i303.LocaleCubit>(),
        gh<_i34.Clock>(),
        gh<_i926.PlusAccess>(),
        gh<_i504.HintStore>(),
      ),
    );
    gh.factory<_i145.ProfileSetupCubit>(
      () => _i145.ProfileSetupCubit(
        gh<_i222.ProfileRepository>(),
        gh<_i411.AvatarPhotoSource>(),
        gh<_i161.AuthRepository>(),
      ),
    );
    gh.factory<_i19.SendPasswordResetUseCase>(
      () => _i19.SendPasswordResetUseCase(gh<_i161.AuthRepository>()),
    );
    gh.factory<_i884.SignInWithAppleUseCase>(
      () => _i884.SignInWithAppleUseCase(gh<_i161.AuthRepository>()),
    );
    gh.factory<_i1071.SignInWithEmailUseCase>(
      () => _i1071.SignInWithEmailUseCase(gh<_i161.AuthRepository>()),
    );
    gh.factory<_i676.SignInWithGoogleUseCase>(
      () => _i676.SignInWithGoogleUseCase(gh<_i161.AuthRepository>()),
    );
    gh.factory<_i1069.SignOutUseCase>(
      () => _i1069.SignOutUseCase(gh<_i161.AuthRepository>()),
    );
    gh.factory<_i556.SignUpWithEmailUseCase>(
      () => _i556.SignUpWithEmailUseCase(gh<_i161.AuthRepository>()),
    );
    gh.factory<_i793.SignOutCubit>(
      () => _i793.SignOutCubit(
        gh<_i951.SyncEngine>(),
        gh<_i674.AppDatabase>(),
        gh<_i1069.SignOutUseCase>(),
        gh<_i350.SessionCubit>(),
      ),
    );
    gh.factory<_i954.CheckinCubit>(
      () => _i954.CheckinCubit(
        gh<_i607.WeekInputsSource>(),
        gh<_i34.Clock>(),
        gh<_i102.WeeklyCheckinScheduler>(),
      ),
    );
    gh.factory<_i119.AuthCubit>(
      () => _i119.AuthCubit(
        gh<_i884.SignInWithAppleUseCase>(),
        gh<_i676.SignInWithGoogleUseCase>(),
        gh<_i1071.SignInWithEmailUseCase>(),
        gh<_i556.SignUpWithEmailUseCase>(),
        gh<_i19.SendPasswordResetUseCase>(),
        gh<_i1069.SignOutUseCase>(),
      ),
    );
    gh.lazySingleton<_i993.SessionAnalytics>(
      () => _i993.SessionAnalytics(
        gh<_i350.SessionCubit>(),
        gh<_i926.PlusAccess>(),
        gh<_i354.InstallAttribution>(),
      ),
    );
    gh.lazySingleton<_i35.AppActionDispatcher>(
      () => _i35.AppActionDispatcher(
        gh<_i350.SessionCubit>(),
        gh<_i251.WatchListsUseCase>(),
        gh<_i195.AddItemUseCase>(),
        gh<_i365.LastUsedList>(),
        gh<_i274.AppActionUi>(),
      ),
    );
    gh.factory<_i380.DeleteAccountUseCase>(
      () => _i380.DeleteAccountUseCase(
        gh<_i161.AuthRepository>(),
        gh<_i306.AppleAuthApi>(),
      ),
    );
    gh.lazySingleton<_i780.PushUi>(
      () => _i288.RootPushUi(
        gh<_i372.RootNavigator>(),
        gh<_i224.AppRouter>(),
        gh<_i35.AppActionDispatcher>(),
      ),
    );
    gh.factory<_i660.ChangeCurrencyCubit>(
      () => _i660.ChangeCurrencyCubit(
        gh<_i773.SetPartnershipCurrencyUseCase>(),
        gh<_i350.SessionCubit>(),
        gh<_i606.CurrentPartnership>(),
      ),
    );
    gh.lazySingleton<_i596.CategoryBudgetWatcher>(
      () => _i596.CategoryBudgetWatcher(
        gh<_i350.SessionCubit>(),
        gh<_i76.WatchCategoriesUseCase>(),
        gh<_i777.WatchMonthTransactionsUseCase>(),
        gh<_i606.CurrentPartnership>(),
        gh<_i926.PlusAccess>(),
        gh<_i784.BudgetAlertPrefsStore>(),
        gh<_i504.HintStore>(),
        gh<_i21.NotificationGateway>(),
        gh<_i303.LocaleCubit>(),
        gh<_i34.Clock>(),
        gh<_i281.InitialPullSignal>(),
      ),
    );
    gh.factory<_i326.EditMonthlyBudgetCubit>(
      () => _i326.EditMonthlyBudgetCubit(
        gh<_i342.SetPartnershipMonthlyBudgetUseCase>(),
        gh<_i350.SessionCubit>(),
        gh<_i606.CurrentPartnership>(),
      ),
    );
    gh.lazySingleton<_i56.NotificationTapRouter>(
      () => _i56.NotificationTapRouter(
        gh<_i21.NotificationGateway>(),
        gh<_i595.PushGateway>(),
        gh<_i35.AppActionDispatcher>(),
      ),
    );
    gh.factory<_i1044.DeleteAccountCubit>(
      () => _i1044.DeleteAccountCubit(
        gh<_i951.SyncEngine>(),
        gh<_i380.DeleteAccountUseCase>(),
        gh<_i350.SessionCubit>(),
      ),
    );
    gh.lazySingleton<_i687.QuickActionsService>(
      () => _i687.QuickActionsService(
        gh<_i481.QuickActionsGateway>(),
        gh<_i35.AppActionDispatcher>(),
        gh<_i350.SessionCubit>(),
        gh<_i251.WatchListsUseCase>(),
        gh<_i303.LocaleCubit>(),
      ),
    );
    gh.lazySingleton<_i649.PushCoordinator>(
      () => _i649.PushCoordinator(
        gh<_i595.PushGateway>(),
        gh<_i996.PushRegistrar>(),
        gh<_i350.SessionCubit>(),
        gh<_i780.PushUi>(),
        gh<_i303.LocaleCubit>(),
        gh<_i504.HintStore>(),
      ),
    );
    gh.lazySingleton<_i615.DeepLinkService>(
      () => _i615.DeepLinkService(
        gh<_i615.DeepLinkSource>(),
        gh<_i35.AppActionDispatcher>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i1022.RegisterModule {}
