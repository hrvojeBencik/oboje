import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';

import '../../core/db/converters.dart'
    show CategoryKind, ListType, Payer, TransactionType;
import '../../core/di/injection.dart';
import '../../core/plus/debug_purchase_service.dart';
import '../../core/plus/plus_access.dart';
import '../../core/plus/plus_feature.dart';
import '../../core/plus/plus_status.dart';
import '../../core/sync/sync_status.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme.dart';
import '../../features/calendar/domain/entities/event.dart';
import '../../features/calendar/presentation/widgets/agenda_event_row.dart';
import '../../features/finance/domain/entities/category.dart';
import '../../features/plus/presentation/plus_gate.dart';
import '../../features/finance/domain/entities/fund.dart';
import '../../features/finance/domain/entities/transaction.dart';
import '../../features/finance/presentation/widgets/fund_card.dart';
import '../../features/finance/presentation/widgets/transaction_row.dart';
import '../../features/lists/domain/entities/shopping_list.dart';
import '../../features/lists/presentation/widgets/list_card.dart';
import '../../features/pairing/presentation/widgets/enter_code_cells.dart';
import '../../features/finance/domain/balance.dart';
import '../../features/finance/presentation/widgets/settle_up_sheet.dart';
import '../widgets/app_amount_numpad.dart';
import '../widgets/app_amount_text.dart';
import '../widgets/app_balance_hero.dart';
import '../widgets/app_avatar.dart';
import '../widgets/app_avatar_pair.dart';
import '../widgets/app_badge.dart';
import '../widgets/app_bottom_sheet.dart';
import '../widgets/app_budget_bar.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_check_row.dart';
import '../widgets/app_chip.dart';
import '../widgets/app_confirm_dialog.dart';
import '../widgets/app_countdown_card.dart';
import '../widgets/app_empty_state.dart';
import '../widgets/app_large_title_header.dart';
import '../widgets/app_large_title_scroll_view.dart';
import '../widgets/app_section_header.dart';
import '../widgets/app_segmented_control.dart';
import '../widgets/app_skeleton.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/app_sync_status_bar.dart';
import '../widgets/app_tab_bar.dart';
import '../widgets/app_text_field.dart';
import '../widgets/app_week_strip.dart';

/// Opens the gallery. Does nothing outside debug builds.
void openComponentGallery(BuildContext context) {
  if (!kDebugMode) return;
  Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(builder: (_) => const ComponentGalleryScreen()),
  );
}

/// Debug-only page showing every restyled design-system component in its
/// states, with its own light/dark switch so both themes can be checked
/// without changing the system setting. Fixture data only; nothing here
/// reads or writes the database.
class ComponentGalleryScreen extends StatefulWidget {
  const ComponentGalleryScreen({super.key});

  @override
  State<ComponentGalleryScreen> createState() => _ComponentGalleryScreenState();
}

class _ComponentGalleryScreenState extends State<ComponentGalleryScreen> {
  Brightness _brightness = Brightness.dark;

  @override
  Widget build(BuildContext context) {
    return AnimatedTheme(
      data: AppTheme.of(_brightness),
      child: Builder(
        builder: (BuildContext context) => Scaffold(
          backgroundColor: context.colors.bg,
          body: SafeArea(
            bottom: false,
            child: _Gallery(
              brightness: _brightness,
              onToggle: () => setState(
                () => _brightness = _brightness == Brightness.dark
                    ? Brightness.light
                    : Brightness.dark,
              ),
            ),
          ),
          bottomNavigationBar: AppTabBar(
            currentIndex: 2,
            onTap: (_) {},
            onFabPressed: () {},
            items: const [
              AppTabItem(icon: Icons.home_outlined, label: 'Home'),
              AppTabItem(icon: Icons.checklist_rounded, label: 'Lists'),
              AppTabItem(
                icon: Icons.account_balance_wallet_outlined,
                label: 'Money',
              ),
              AppTabItem(
                icon: Icons.calendar_today_outlined,
                label: 'Calendar',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Gallery extends StatefulWidget {
  const _Gallery({required this.brightness, required this.onToggle});

  final Brightness brightness;
  final VoidCallback onToggle;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int _segment = 0;
  int _chip = 0;
  bool _checked = false;
  String _amount = '42,80';
  String _code = 'K7M';
  int _syncIndex = 0;
  int _settleDemoBalance = 8450;
  DateTime _stripDay = DateTime(2026, 11, 16);
  bool _stripMonth = false;

  static final DateTime _now = DateTime(2026, 11, 16, 12);

  void _key(String k) => setState(() {
    if (k == 'backspace') {
      if (_amount.isNotEmpty) {
        _amount = _amount.substring(0, _amount.length - 1);
      }
    } else if (k == ',') {
      if (!_amount.contains(',')) _amount += ',';
    } else {
      _amount = _amount == '0' ? k : _amount + k;
    }
  });

  Transaction _tx(TransactionType type, Payer payer, String note, int amount) =>
      Transaction(
        id: note,
        amount: amount,
        type: type,
        paidBy: payer,
        occurredOn: _now,
        note: note,
        createdBy: 'u1',
        updatedAt: _now,
      );

  static const Category _groceries = Category(
    id: 'c',
    name: 'Groceries',
    icon: 'cart',
    color: '#000000',
    kind: CategoryKind.expense,
  );

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    const List<SyncStatus> statuses = <SyncStatus>[
      SyncStatus.pending,
      SyncStatus.error,
      SyncStatus.idle,
    ];
    Widget section(String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.space6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSectionHeader(title: title),
          const SizedBox(height: AppSpacing.space2),
          ...children,
        ],
      ),
    );
    const SizedBox gap = SizedBox(
      height: AppSpacing.space2,
      width: AppSpacing.space2,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        AppLargeTitleHeader(
          title: 'Components',
          subtitle: 'Debug gallery · ${widget.brightness.name}',
          backLabel: 'Back',
          onBack: () => Navigator.of(context).pop(),
          titleInset: 0,
          actions: [
            AppButton(
              key: const Key('galleryThemeToggle'),
              label: widget.brightness == Brightness.dark ? 'Light' : 'Dark',
              variant: AppButtonVariant.ghost,
              size: AppButtonSize.small,
              expand: false,
              onPressed: widget.onToggle,
            ),
          ],
        ),
        section('Large title, collapsing', [
          SizedBox(
            height: 360,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.radiusLg),
              child: AppLargeTitleScrollView(
                title: 'Finance',
                actions: [
                  IconButton(onPressed: () {}, icon: const Icon(Icons.add)),
                ],
                slivers: [
                  SliverList.builder(
                    itemCount: 30,
                    itemBuilder: (BuildContext context, int i) => Padding(
                      padding: const EdgeInsets.all(AppSpacing.space3),
                      child: Text('Row ${i + 1}'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ]),
        section('Buttons', [
          AppButton(label: 'Save expense', onPressed: () {}),
          gap,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AppButton(label: 'Settle up', onPressed: () {}, expand: false),
              AppButton(
                label: 'Cancel',
                variant: AppButtonVariant.secondary,
                onPressed: () {},
                expand: false,
              ),
              AppButton(
                label: 'Skip',
                variant: AppButtonVariant.ghost,
                onPressed: () {},
                expand: false,
              ),
              AppButton(
                label: 'Share invite',
                icon: const Icon(Icons.ios_share),
                variant: AppButtonVariant.secondary,
                onPressed: () {},
                expand: false,
              ),
              AppButton(
                label: 'Delete account',
                variant: AppButtonVariant.danger,
                onPressed: () {},
                expand: false,
              ),
              AppButton(
                label: 'Add',
                size: AppButtonSize.small,
                onPressed: () {},
                expand: false,
              ),
              const AppButton(label: 'Connect', onPressed: null, expand: false),
              const AppButton(
                label: 'Saving',
                onPressed: null,
                loading: true,
                expand: false,
              ),
            ],
          ),
        ]),
        section('Balance hero', [
          AppBalanceHero(
            balance: 8450,
            partnerName: 'Luka',
            currency: 'EUR',
            since: DateTime(2026, 10, 1),
            onSettle: () {},
          ),
          gap,
          AppBalanceHero(
            balance: -3100,
            partnerName: 'Luka',
            currency: 'EUR',
            since: DateTime(2026, 10, 1),
            onSettle: () {},
          ),
          gap,
          AppBalanceHero(
            balance: 0,
            partnerName: 'Luka',
            currency: 'EUR',
            since: DateTime(2026, 11, 12),
          ),
        ]),
        section('Settle up (tap to play)', [
          AppBalanceHero(
            balance: _settleDemoBalance,
            partnerName: 'Luka',
            currency: 'EUR',
            since: DateTime(2026, 10, 1),
            onSettle: () => showSettleUpSheet(
              context,
              balance: RunningBalance(
                amount: _settleDemoBalance,
                since: DateTime(2026, 10, 1),
                months: [
                  (month: DateTime(2026, 11), amount: _settleDemoBalance),
                ],
              ),
              myName: 'Mia',
              partnerName: 'Luka',
              currency: 'EUR',
              onConfirm: () async {
                setState(() => _settleDemoBalance = 0);
              },
            ),
          ),
          gap,
          AppButton(
            label: 'Reset balance',
            variant: AppButtonVariant.secondary,
            expand: false,
            onPressed: () => setState(() => _settleDemoBalance = 8450),
          ),
        ]),
        section('Chips and segmented control', [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (int i, String l) in const <String>[
                  'Groceries',
                  'Home',
                  'Bills',
                  'Fun',
                ].indexed) ...[
                  AppChip(
                    label: l,
                    selected: _chip == i,
                    onTap: () => setState(() => _chip = i),
                  ),
                  gap,
                ],
                AppChip(
                  label: 'Mia',
                  icon: const AppAvatar(initials: 'M', size: AppAvatar.sizeXs),
                  onTap: () {},
                ),
              ],
            ),
          ),
          gap,
          AppSegmentedControl(
            segments: const ['Expense', 'Income', 'Fund'],
            selectedIndex: _segment,
            onChanged: (int i) => setState(() => _segment = i),
          ),
        ]),
        section('Text fields', [
          const AppTextField(label: 'List name', hint: 'Kitchen renovation'),
          gap,
          const AppTextField(
            label: 'Email',
            hint: 'mia@example',
            errorText: 'Enter a full email address, like name@example.com',
          ),
        ]),
        section('Amount and numpad', [
          Center(child: AppAmountText('€$_amount')),
          gap,
          AppAmountNumpad(onKey: _key),
        ]),
        section('Code cells', [
          EnterCodeCells(
            code: _code,
            onChanged: (String v) => setState(() => _code = v.toUpperCase()),
          ),
        ]),
        section('Check rows and list card', [
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                AppCheckRow(
                  text: 'Oat milk',
                  checked: _checked,
                  onChanged: (bool v) => setState(() => _checked = v),
                  trailing: Text('×2', style: context.textStyles.caption),
                ),
                Divider(height: 1, color: c.line),
                AppCheckRow(
                  text: 'Cabinet handles ×12',
                  checked: true,
                  onChanged: (_) {},
                  trailing: const AppBadge(
                    label: '€89 logged',
                    tone: AppBadgeTone.linked,
                  ),
                ),
              ],
            ),
          ),
          gap,
          ListCard(
            list: ShoppingList(
              id: 'l',
              name: 'Groceries',
              type: ListType.simple,
              position: 0,
              createdBy: 'u1',
              updatedAt: _now,
              openCount: 5,
              totalCount: 7,
            ),
            currency: 'EUR',
            onTap: () {},
          ),
        ]),
        section('Budget bar', [
          const AppBudgetBar(
            budget: 300000,
            planned: 210000,
            spent: 124000,
            currency: 'EUR',
          ),
          gap,
          const AppBudgetBar(
            budget: 300000,
            planned: 318000,
            spent: 318000,
            currency: 'EUR',
          ),
          gap,
          const AppBudgetBar(
            budget: 300000,
            planned: 210000,
            spent: 124000,
            currency: 'EUR',
            compact: true,
          ),
        ]),
        section('Avatars', [
          const Wrap(
            spacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppAvatar(initials: 'M', size: AppSizing.avatarLarge),
              AppAvatar(initials: 'M'),
              AppAvatar(initials: 'M', size: AppSizing.avatarSmall),
              AppAvatar(
                initials: 'L',
                tone: AppAvatarTone.partner,
                size: AppSizing.avatarLarge,
              ),
              AppAvatar(initials: 'L', tone: AppAvatarTone.partner),
              AppAvatarPair(
                first: 'M',
                second: 'L',
                size: AppSizing.avatarLarge,
              ),
            ],
          ),
        ]),
        section('Money', [
          AppCard(
            child: Column(
              children: [
                TransactionRow(
                  transaction: _tx(
                    TransactionType.expense,
                    Payer.user1,
                    'Konzum',
                    4280,
                  ),
                  category: _groceries,
                  fund: null,
                  currency: 'EUR',
                  myName: 'Mia',
                  partnerName: 'Luka',
                ),
                TransactionRow(
                  transaction: _tx(
                    TransactionType.expense,
                    Payer.shared,
                    'Rent',
                    65000,
                  ),
                  category: _groceries,
                  fund: null,
                  currency: 'EUR',
                  myName: 'Mia',
                  partnerName: 'Luka',
                ),
                TransactionRow(
                  transaction: _tx(
                    TransactionType.income,
                    Payer.user1,
                    'Salary',
                    240000,
                  ),
                  category: _groceries,
                  fund: null,
                  currency: 'EUR',
                  myName: 'Mia',
                  partnerName: 'Luka',
                  showDivider: false,
                ),
              ],
            ),
          ),
          gap,
          const FundCard(
            fund: Fund(
              id: 'f',
              name: 'Summer in Lisbon',
              icon: 'plane',
              targetAmount: 240000,
              balance: 115000,
            ),
            currency: 'EUR',
          ),
        ]),
        section('Calendar', [
          AppSegmentedControl(
            segments: const <String>['Week', 'Month'],
            selectedIndex: _stripMonth ? 1 : 0,
            onChanged: (int i) => setState(() => _stripMonth = i == 1),
          ),
          gap,
          AppWeekStrip(
            selectedDay: _stripDay,
            today: DateTime(_now.year, _now.month, _now.day),
            monthView: _stripMonth,
            dayInfo: (DateTime first, DateTime last) =>
                <DateTime, AppWeekStripDay>{
                  DateTime(2026, 11, 10): AppWeekStripDay(
                    dots: <Color>[c.me],
                    eventCount: 1,
                  ),
                  DateTime(2026, 11, 16): AppWeekStripDay(
                    dots: <Color>[c.me, c.partner],
                    eventCount: 2,
                  ),
                  DateTime(2026, 11, 21): AppWeekStripDay(
                    dots: <Color>[c.partner],
                    eventCount: 1,
                  ),
                },
            onDaySelected: (DateTime d) => setState(() => _stripDay = d),
          ),
          gap,
          AppCard(
            child: Column(
              children: [
                AgendaEventRow(
                  event: Event(
                    id: 'e1',
                    title: 'Dinner at Noel',
                    startsAt: _now.add(const Duration(days: 2, hours: 7)),
                    createdBy: 'u1',
                    updatedAt: _now,
                  ),
                  isPinned: false,
                ),
                AgendaEventRow(
                  event: Event(
                    id: 'e2',
                    title: "Luka's mum's birthday",
                    startsAt: _now.add(const Duration(days: 3)),
                    allDay: true,
                    createdBy: 'u2',
                    updatedAt: _now,
                  ),
                  isPinned: true,
                  showDivider: false,
                ),
              ],
            ),
          ),
          gap,
          AppCountdownCard(
            title: 'Anniversary',
            target: _now.add(const Duration(days: 12)),
            now: _now,
            subtitle: 'Fri 27 Nov · repeats yearly',
            hero: true,
          ),
          gap,
          AppCountdownCard(
            title: 'Flight out',
            target: _now.add(const Duration(days: 143)),
            now: _now,
            subtitle: 'Lisbon',
            pinned: false,
          ),
        ]),
        section('Badges', [
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AppBadge(label: 'Synced', tone: AppBadgeTone.success),
              AppBadge(label: 'Waiting to sync', tone: AppBadgeTone.waiting),
              AppBadge(label: 'Overdue', tone: AppBadgeTone.problem),
              AppBadge(label: '€89 logged', tone: AppBadgeTone.linked),
              AppBadge(label: 'Pinned'),
            ],
          ),
        ]),
        section('Sync status bar', [
          SizedBox(
            height: 96,
            child: AppSyncStatusBar(
              status: statuses[_syncIndex],
              child: const SizedBox.expand(),
            ),
          ),
          gap,
          const SizedBox(
            height: 96,
            child: AppSyncStatusBar(
              status: SyncStatus.idle,
              offline: true,
              child: SizedBox.expand(),
            ),
          ),
          gap,
          AppButton(
            label: 'Next sync state',
            variant: AppButtonVariant.secondary,
            size: AppButtonSize.small,
            expand: false,
            onPressed: () =>
                setState(() => _syncIndex = (_syncIndex + 1) % statuses.length),
          ),
        ]),
        section('Skeleton', [const AppSkeletonList(rows: 2)]),
        section('Empty state', [
          const AppEmptyState(
            title: 'Nothing to buy yet',
            body:
                'Add the first thing you both need. Luka will see it the '
                'moment you do.',
            actionLabel: 'New list',
            myInitial: 'M',
            partnerInitial: 'L',
          ),
        ]),
        section('Sheets, dialogs and snackbars', [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AppButton(
                label: 'Sheet',
                variant: AppButtonVariant.secondary,
                expand: false,
                onPressed: () => AppBottomSheet.show<void>(
                  context,
                  title: 'Add',
                  child: const Text('Expense · List item · Event'),
                ),
              ),
              AppButton(
                label: 'Dialog',
                variant: AppButtonVariant.secondary,
                expand: false,
                onPressed: () => showAppConfirmDialog(
                  context,
                  title: 'Sign out with unsaved changes?',
                  body:
                      "3 changes haven't reached the server yet. If you sign "
                      'out now they are lost.',
                  cancelLabel: 'Stay signed in',
                  confirmLabel: 'Sign out anyway',
                ),
              ),
              AppButton(
                label: 'Undo snackbar',
                variant: AppButtonVariant.secondary,
                expand: false,
                onPressed: () => ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: const AppSnackBarContent(
                        message: 'Deleted "Wall paint 5 L"',
                        drain: Duration(seconds: 8),
                      ),
                      duration: const Duration(seconds: 8),
                      action: SnackBarAction(label: 'Undo', onPressed: () {}),
                    ),
                  ),
              ),
              AppButton(
                label: 'Saved snackbar',
                variant: AppButtonVariant.secondary,
                expand: false,
                onPressed: () => ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(
                      content: AppSnackBarContent(
                        message: 'Expense saved',
                        confirm: true,
                      ),
                    ),
                  ),
              ),
            ],
          ),
        ]),
        if (getIt.isRegistered<PlusAccess>())
          section('Oboje Plus (debug)', [
            _PlusDebug(access: getIt<PlusAccess>()),
          ]),
      ],
    );
  }
}

/// Debug-only controls for Oboje Plus: a switch that grants Plus locally
/// (never sent anywhere, gone on restart), and buttons that open the
/// paywall against the real (not available yet) store and against a fake
/// store whose purchase grants Plus.
class _PlusDebug extends StatelessWidget {
  const _PlusDebug({required this.access});

  final PlusAccess access;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<PlusStatus>(
      valueListenable: access.listenable,
      builder: (BuildContext context, PlusStatus status, Widget? _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            key: const Key('galleryPlusSwitch'),
            contentPadding: EdgeInsets.zero,
            title: const Text('Grant Plus locally'),
            subtitle: Text(status.isActive ? 'Plus is active' : 'Free tier'),
            value: access.debugGrant,
            onChanged: (bool v) => access.debugGrant = v,
          ),
          Wrap(
            spacing: AppSpacing.space2,
            runSpacing: AppSpacing.space2,
            children: [
              AppButton(
                key: const Key('galleryPaywallButton'),
                label: 'Paywall (store unavailable)',
                variant: AppButtonVariant.secondary,
                expand: false,
                onPressed: () => unawaited(showPlusPaywall(context)),
              ),
              AppButton(
                key: const Key('galleryPaywallFakeButton'),
                label: 'Paywall (fake store)',
                variant: AppButtonVariant.secondary,
                expand: false,
                onPressed: () => unawaited(
                  showPlusPaywall(
                    context,
                    feature: PlusFeature.photos,
                    purchaseService: DebugPurchaseService(access),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
