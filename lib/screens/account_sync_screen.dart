import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/account_sync_provider.dart';
import '../providers/theme_provider.dart';
import '../services/ffi_service.dart';
import '../services/translation_service.dart';
import '../theme/app_design.dart';
import '../widgets/account_sync_summary_sheet.dart';
import '../widgets/genie_app_bar.dart';
import '../widgets/household_readers_section.dart';

/// Hub for the multi-device account sync feature.
///
/// Signed out: explains the feature and offers create / join. Signed in: shows
/// the account email, the authorized device list, and add-device / sign-out
/// actions.
///
/// Both the "Compte chiffré" and "Partager l'accès" settings entries land
/// here (one account screen, no separate share flow). [shareIntent] carries
/// which entry was tapped so the title and the contextual note acknowledge
/// the share intent instead of silently showing the same screen.
/// Desktop: cap the content column so the cards and the action-button stack
/// keep a hand-friendly width instead of stretching across the window.
/// Narrower than [AppDesign.maxContentWidth] (900, meant for long settings
/// lists): this screen is a short action stack, closer to an auth form.
const double _maxBodyWidth = 560.0;

class AccountSyncScreen extends StatefulWidget {
  final bool shareIntent;

  const AccountSyncScreen({super.key, this.shareIntent = false});

  @override
  State<AccountSyncScreen> createState() => _AccountSyncScreenState();
}

class _AccountSyncScreenState extends State<AccountSyncScreen> {
  late final AccountSyncProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = context.read<AccountSyncProvider>();
    _pullNotices = _provider.lanPullNotices.listen(_showPullNotice);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  StreamSubscription<AccountLanPullNotice>? _pullNotices;

  @override
  void dispose() {
    unawaited(_pullNotices?.cancel());
    super.dispose();
  }

  /// Another device of the account just synced with this one over the local
  /// network: nobody tapped here, so say it.
  void _showPullNotice(AccountLanPullNotice notice) {
    if (!mounted) return;
    final text = _t(
      notice.messageKey,
    ).replaceAll('{name}', notice.deviceName ?? '');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  /// Surplus book rows the duplicate merge would remove (ADR-070). Zero hides
  /// the banner entirely: nothing is said to a reader with nothing to repair.
  int _duplicateSurplus = 0;

  /// Serial of the latest count in flight. Entering the screen and finishing a
  /// sync cycle both ask for one without awaiting it, so two can overlap; only
  /// the newest may land, or a slow older answer would restore the count the
  /// cycle just corrected.
  int _duplicateCountSerial = 0;

  /// Whether this build can exchange with a device on the local network: the
  /// section is absent on builds without the account-sync data leg.
  bool _lanCapable = false;

  Future<void> _load() async {
    await _provider.refreshStatus();
    if (!mounted) return;
    if (_provider.signedIn) {
      await _provider.refreshDevices();
      if (!mounted) return;
      unawaited(_refreshLan());
      // Not awaited: the banner is an offer, not part of the screen's state.
      // Blocking the first paint on a whole-library count would make the
      // account screen slower the bigger the library, for a strip that is
      // usually absent.
      unawaited(_refreshDuplicates());
    }
  }

  /// Look for the account's other devices on the local network. Quiet, and
  /// never blocks the first paint: the section fills in when the answer comes.
  Future<void> _refreshLan() async {
    var capable = false;
    try {
      capable = await _provider.accountSyncCapable();
    } catch (_) {
      // No answer means no section: the hub road above is unaffected.
    }
    if (!mounted) return;
    setState(() => _lanCapable = capable);
    if (capable) await _provider.refreshLanDevices();
  }

  /// Sync with one device over the local network, then say how it went.
  Future<void> _syncWithLanDevice(AccountLanDevice device) async {
    final key = await _provider.syncWithLanDevice(device.deviceId);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(_t(key))));
    unawaited(_refreshDuplicates());
  }

  /// Count the duplicates a joined library carries. Writes nothing, and a
  /// failure is swallowed: a count that cannot run must not break the account
  /// screen, it just means no banner this time.
  ///
  /// Counting only, never the full preview: the number is the whole point here,
  /// and the backend owns its definition so this screen and the repair screen
  /// can never disagree about what a surplus is.
  Future<void> _refreshDuplicates() async {
    final serial = ++_duplicateCountSerial;
    try {
      final surplus = await FfiService().countDuplicateSurplus();
      if (!mounted || serial != _duplicateCountSerial) return;
      setState(() => _duplicateSurplus = surplus);
    } catch (e) {
      debugPrint('AccountSyncScreen duplicate count skipped: $e');
    }
  }

  String _t(String key) => TranslationService.translate(context, key);

  /// True while a destination pushed from this screen is still on top.
  ///
  /// go_router 17 derives a page's key from the route OBJECT (`match.dart`:
  /// `ValueKey(route.hashCode.toString())`), not from the navigation that
  /// produced it, so pushing one route twice puts two pages carrying the SAME
  /// key into the Navigator and the framework asserts
  /// (`!keyReservation.contains(key)`). A double tap on any button below would
  /// be enough, and every one of them goes through here.
  ///
  /// This is NOT what caused the crash on the duplicates screen: that one came
  /// from the route living under the ShellRoute while this screen is top-level
  /// (see the route comment in `main.dart`). The guard is kept because the
  /// double-tap collision is real on its own.
  bool _navigating = false;

  Future<void> _openAndReload(String location) async {
    if (_navigating) return;
    _navigating = true;
    try {
      await context.push<void>(location);
    } finally {
      _navigating = false;
    }
    if (!mounted) return;
    await _load();
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_t('account_sync_logout_confirm_title')),
        content: Text(_t('account_sync_logout_confirm_body')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(_t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(_t('account_sync_logout')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _provider.logout();
  }

  /// Confirm and remove another device from the account (soft revocation). The
  /// copy is deliberately honest: the device stops syncing but keeps the data it
  /// already downloaded (it is not a security lock — see the removal note).
  Future<void> _confirmRemoveDevice(AccountDevice device) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_t('account_sync_remove_device_confirm_title')),
        content: Text(
          // Removing a row removes every connection it stands for: say so.
          device.connectionCount > 1
              ? TranslationService.translate(
                  ctx,
                  'account_sync_remove_device_group_confirm_body',
                  params: {
                    'name': device.name,
                    'count': '${device.connectionCount}',
                  },
                )
              : TranslationService.translate(
                  ctx,
                  'account_sync_remove_device_confirm_body',
                  params: {'name': device.name},
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(_t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(_t('account_sync_remove_device_button')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    // Until the removal that keeps the device's data goes through, or the user
    // gives up on it.
    while (true) {
      try {
        await _provider.removeDevice(device.deviceId);
        // The removal synced first: same reason as after a manual cycle.
        unawaited(_refreshDuplicates());
        return;
      } catch (e) {
        if (!mounted) return;
        // This device has read nothing of the account yet: removing now would
        // lose it everything the other device brought.
        if (e.toString().contains('restart_required')) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_t('account_sync_restart_required_title')),
            ),
          );
          return;
        }
      }
      // A device must stay removable when the account cannot sync, which that
      // very device can cause. Removing it without its data is offered, never
      // done silently, and trying again stays the main action: most failures
      // pass.
      if (!mounted) return;
      final choice = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          scrollable: true,
          title: Text(_t('account_sync_remove_device_anyway_title')),
          content: Text(
            TranslationService.translate(
              ctx,
              'account_sync_remove_device_anyway_body',
              params: {'name': device.name},
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(_t('cancel')),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop('anyway'),
              child: Text(_t('account_sync_remove_device_anyway_button')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop('retry'),
              child: Text(_t('retry')),
            ),
          ],
        ),
      );
      if (!mounted || choice == null) return;
      if (choice == 'anyway') break;
    }
    try {
      await _provider.removeDevice(device.deviceId, keepItsData: false);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_t('account_sync_remove_device_error'))),
      );
    }
  }

  /// Manually trigger one sync cycle and show a human confirmation. The
  /// JSON-to-message mapping lives in the provider (shared with the
  /// springboard summary sheet).
  Future<void> _syncNow() async {
    final key = await _provider.syncNowMessageKey();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(_t(key))));
    // A cycle that just pulled another device's library is exactly when
    // duplicates appear, so the banner is re-evaluated here rather than only
    // on entry (ADR-070 D1: the repair is offered, never applied).
    unawaited(_refreshDuplicates());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GenieAppBar(
        // The share title has a dedicated SHORT form: GenieAppBar hides the
        // whole title block (title + library subtitle) when the measured
        // title cannot fit next to the action buttons, and the full tile
        // label ("Partager l'accès à ma bibliothèque") never fits.
        title: _t(
          widget.shareIntent
              ? 'account_share_access_short_title'
              : 'account_sync_title',
        ),
        actions: [
          Consumer<AccountSyncProvider>(
            builder: (context, p, _) => p.signedIn
                ? IconButton(
                    icon: const Icon(Icons.refresh),
                    tooltip: _t('retry'),
                    onPressed: p.busy ? null : _load,
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      body: Container(
        // Expand: the Scaffold gives its body loose constraints, so without
        // this the gradient container shrink-wraps the (short) content and
        // the plain scaffold background shows below it on tall windows.
        constraints: const BoxConstraints.expand(),
        decoration: BoxDecoration(
          gradient: AppDesign.pageGradientForTheme(
            context.watch<ThemeProvider>().themeStyle,
          ),
        ),
        child: SafeArea(
          child: Consumer<AccountSyncProvider>(
            builder: (context, p, _) {
              return RefreshIndicator(
                onRefresh: _load,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppDesign.spacingMd),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: _maxBodyWidth,
                      ),
                      child: p.signedIn
                          ? _SignedInView(
                              provider: p,
                              shareIntent: widget.shareIntent,
                              duplicateSurplus: _duplicateSurplus,
                              onAddDevice: () =>
                                  _openAndReload('/account-sync/add-device'),
                              onChangePassphrase: () => _openAndReload(
                                '/account-sync/change-passphrase',
                              ),
                              onLogout: _confirmLogout,
                              onSyncNow: _syncNow,
                              lanCapable: _lanCapable,
                              onSyncWithLanDevice: _syncWithLanDevice,
                              onRemoveDevice: _confirmRemoveDevice,
                              onOpenDuplicates: () =>
                                  _openAndReload('/duplicate-books'),
                            )
                          : _SignedOutView(
                              shareIntent: widget.shareIntent,
                              onCreate: () =>
                                  _openAndReload('/account-sync/create'),
                              onJoin: () =>
                                  _openAndReload('/account-sync/join'),
                              onPair: () =>
                                  _openAndReload('/account-sync/pair'),
                            ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Shared section header with the screen-reader header role.
/// Shown only when the joined library actually carries duplicates (ADR-070).
///
/// Joining an account from a device that already held its own copies leaves two
/// rows per shared book, and nothing repairs that on its own. The banner says
/// how many rows are in surplus and opens the repair; it never merges anything
/// by itself.
class _DuplicateBanner extends StatelessWidget {
  final int surplus;
  final VoidCallback onOpen;
  const _DuplicateBanner({required this.surplus, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppDesign.spacingMd),
      decoration: BoxDecoration(
        color: cs.tertiaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppDesign.radiusLarge),
        border: Border.all(color: cs.tertiary.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(child: Icon(Icons.copy_all_outlined, size: 20)),
              const SizedBox(width: AppDesign.spacingSm),
              Expanded(
                child: Text(
                  TranslationService.translate(
                    context,
                    'duplicates_banner_body',
                    params: {'count': '$surplus'},
                  ),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDesign.spacingSm),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FilledButton.tonal(
              onPressed: onOpen,
              child: Text(
                TranslationService.translate(context, 'duplicates_banner_cta'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SignedOutView extends StatelessWidget {
  final bool shareIntent;
  final VoidCallback onCreate;
  final VoidCallback onJoin;
  final VoidCallback onPair;
  const _SignedOutView({
    required this.shareIntent,
    required this.onCreate,
    required this.onJoin,
    required this.onPair,
  });

  String _t(BuildContext c, String k) => TranslationService.translate(c, k);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _t(context, 'account_sync_signed_out_intro'),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        // The default intro already explains the account; only the share
        // intent needs the extra how-to caption here.
        if (shareIntent) ...[
          const SizedBox(height: AppDesign.spacingMd),
          AccountSyncInfoNote(text: _t(context, 'account_sync_share_note')),
        ],
        const SizedBox(height: AppDesign.spacingLg),
        FilledButton.icon(
          icon: const Icon(Icons.person_add_alt_1),
          onPressed: onCreate,
          label: Text(_t(context, 'account_sync_create_account')),
          style: accountSyncPrimaryActionStyle(context),
        ),
        const SizedBox(height: AppDesign.spacingSm),
        OutlinedButton.icon(
          icon: const Icon(Icons.login),
          onPressed: onJoin,
          label: Text(_t(context, 'account_sync_join_account')),
          style: accountSyncSecondaryActionStyle(context),
        ),
        const SizedBox(height: AppDesign.spacingSm),
        OutlinedButton.icon(
          icon: const Icon(Icons.qr_code_scanner),
          onPressed: onPair,
          label: Text(_t(context, 'account_sync_pair_cta')),
          style: accountSyncSecondaryActionStyle(context),
        ),
      ],
    );
  }
}

class _SignedInView extends StatelessWidget {
  final AccountSyncProvider provider;
  final bool shareIntent;

  /// Surplus book rows the duplicate merge would remove. Zero means no banner.
  final int duplicateSurplus;
  final VoidCallback onAddDevice;
  final VoidCallback onChangePassphrase;
  final VoidCallback onLogout;
  final VoidCallback onSyncNow;
  final bool lanCapable;
  final void Function(AccountLanDevice) onSyncWithLanDevice;
  final void Function(AccountDevice) onRemoveDevice;
  final VoidCallback onOpenDuplicates;
  const _SignedInView({
    required this.provider,
    required this.shareIntent,
    required this.duplicateSurplus,
    required this.onAddDevice,
    required this.onChangePassphrase,
    required this.onLogout,
    required this.onSyncNow,
    required this.lanCapable,
    required this.onSyncWithLanDevice,
    required this.onRemoveDevice,
    required this.onOpenDuplicates,
  });

  String _t(BuildContext c, String k) => TranslationService.translate(c, k);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ConnectedCard(email: provider.status.email),
        if (duplicateSurplus > 0) ...[
          const SizedBox(height: AppDesign.spacingMd),
          _DuplicateBanner(surplus: duplicateSurplus, onOpen: onOpenDuplicates),
        ],
        const SizedBox(height: AppDesign.spacingMd),
        AccountSyncInfoNote(
          text: _t(
            context,
            shareIntent ? 'account_sync_share_note' : 'account_sync_intro_note',
          ),
        ),
        const SizedBox(height: AppDesign.spacingSm),
        AccountSyncSectionHeader(_t(context, 'account_sync_devices_title')),
        AccountSyncSectionSubtitle(
          _t(context, 'account_sync_devices_subtitle'),
        ),
        if (provider.devices.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppDesign.spacingSm),
            child: Text(
              _t(context, 'account_sync_no_devices'),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          )
        else
          ...provider.devices.map(
            (d) => _DeviceTile(
              device: d,
              onRemove: d.isSelf ? null : () => onRemoveDevice(d),
              busy: provider.busy,
            ),
          ),
        // Adding a device sits with the device list, apart from the readers.
        const SizedBox(height: AppDesign.spacingSm),
        OutlinedButton.icon(
          icon: const Icon(Icons.add_to_queue),
          onPressed: onAddDevice,
          label: Text(_t(context, 'account_sync_add_device')),
          style: accountSyncSecondaryActionStyle(context),
        ),
        if (lanCapable)
          _LanSection(provider: provider, onSync: onSyncWithLanDevice),
        const HouseholdReadersSection(),
        // What follows applies to the whole account, not to the readers.
        AccountSyncSectionHeader(
          _t(context, 'account_sync_account_section_title'),
        ),
        AccountSyncSectionSubtitle(
          _t(context, 'account_sync_account_section_subtitle'),
        ),
        FilledButton.icon(
          icon: const Icon(Icons.sync),
          onPressed: provider.busy ? null : onSyncNow,
          label: Text(_t(context, 'account_sync_sync_now')),
          style: accountSyncPrimaryActionStyle(context),
        ),
        const SizedBox(height: AppDesign.spacingSm),
        OutlinedButton.icon(
          icon: const Icon(Icons.password),
          onPressed: provider.busy ? null : onChangePassphrase,
          label: Text(_t(context, 'account_sync_change_passphrase')),
          style: accountSyncSecondaryActionStyle(context),
        ),
        const SizedBox(height: AppDesign.spacingSm),
        TextButton.icon(
          icon: const Icon(Icons.logout),
          onPressed: provider.busy ? null : onLogout,
          label: Text(_t(context, 'account_sync_logout')),
        ),
      ],
    );
  }
}

/// Shared white surface used by the connected-account card and each device row.
/// Rounded, primary-tinted badge that hosts an icon in the sync cards.
Widget _syncIconBadge(BuildContext context, IconData icon) {
  final cs = Theme.of(context).colorScheme;
  return Container(
    padding: const EdgeInsets.all(AppDesign.spacingSm),
    decoration: BoxDecoration(
      color: cs.primary.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(AppDesign.radiusMedium),
    ),
    child: Icon(icon, color: cs.primary),
  );
}

/// Picks a device-appropriate glyph from the device's display name.
IconData _deviceIcon(String name) {
  final n = name.toLowerCase();
  if (n.contains('ipad') || n.contains('tablet')) return Icons.tablet_mac;
  if (n.contains('iphone') ||
      n.contains('android') ||
      n.contains('phone') ||
      n.contains('pixel') ||
      n.contains('galaxy')) {
    return Icons.smartphone;
  }
  if (n.contains('macbook') || n.contains('laptop')) return Icons.laptop_mac;
  if (n.contains('mac') || n.contains('imac')) return Icons.desktop_mac;
  if (n.contains('windows') ||
      n.contains('linux') ||
      n.contains('desktop') ||
      n.contains(' pc')) {
    return Icons.computer;
  }
  return Icons.devices_other;
}

/// Card at the top of the signed-in view: the account the trousseau is bound to.
class _ConnectedCard extends StatelessWidget {
  final String email;
  const _ConnectedCard({required this.email});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppDesign.spacingMd),
      decoration: accountSyncCardDecoration(context),
      child: Row(
        children: [
          _syncIconBadge(context, Icons.verified_user),
          const SizedBox(width: AppDesign.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  TranslationService.translate(
                    context,
                    'account_sync_signed_in_label',
                  ),
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 2),
                Text(
                  email,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The road that does not go through the hub (ADR-075): the account's other
/// devices seen on this network now, each with a button to sync with it. The
/// texts name the road and what it implies (D10): nothing leaves the network,
/// and both devices must be open together.
class _LanSection extends StatelessWidget {
  final AccountSyncProvider provider;
  final void Function(AccountLanDevice) onSync;
  const _LanSection({required this.provider, required this.onSync});

  /// Look again: the list is read when the screen opens, and a mouse cannot
  /// pull to refresh, so the section offers its own button.
  Widget _refreshButton(String Function(String) t) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: TextButton.icon(
      icon: const Icon(Icons.refresh),
      onPressed: provider.lanRefreshing ? null : provider.refreshLanDevices,
      label: Text(t('action_refresh')),
    ),
  );

  @override
  Widget build(BuildContext context) {
    String t(String k) => TranslationService.translate(context, k);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AccountSyncSectionHeader(t('account_lan_title')),
        AccountSyncSectionSubtitle(t('account_lan_subtitle')),
        if (provider.lanDevices.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppDesign.spacingSm),
            child: Text(
              t('account_lan_none'),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          )
        else
          ...provider.lanDevices.map(
            (d) => _LanDeviceTile(
              device: d,
              lastExchange: provider.lastLanExchange(d.deviceId),
              busy: provider.busy,
              onSync: () => onSync(d),
            ),
          ),
        _refreshButton(t),
      ],
    );
  }
}

class _LanDeviceTile extends StatelessWidget {
  final AccountLanDevice device;
  final DateTime? lastExchange;
  final bool busy;
  final VoidCallback onSync;
  const _LanDeviceTile({
    required this.device,
    required this.lastExchange,
    required this.busy,
    required this.onSync,
  });

  @override
  Widget build(BuildContext context) {
    String t(String k) => TranslationService.translate(context, k);
    final last = lastExchange;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: AppDesign.spacingXs),
      padding: const EdgeInsets.all(AppDesign.spacingMd),
      decoration: accountSyncCardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _syncIconBadge(context, Icons.wifi),
              const SizedBox(width: AppDesign.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      device.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (last != null)
                      Text(
                        t('account_lan_last_exchange').replaceAll(
                          '{time}',
                          MaterialLocalizations.of(
                            context,
                          ).formatTimeOfDay(TimeOfDay.fromDateTime(last)),
                        ),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDesign.spacingSm),
          // The device name sits in the label itself, so a screen reader says
          // which device the button syncs with.
          OutlinedButton.icon(
            icon: const Icon(Icons.sync),
            onPressed: busy ? null : onSync,
            label: Text(
              t('account_lan_sync_with').replaceAll('{name}', device.name),
            ),
            style: accountSyncSecondaryActionStyle(context),
          ),
        ],
      ),
    );
  }
}

class _DeviceTile extends StatelessWidget {
  final AccountDevice device;

  /// Removes this device from the account. Null for the current device, which is
  /// removed via sign out instead.
  final VoidCallback? onRemove;

  /// Whether a request is in flight: the remove button stays visible but disabled
  /// (consistent with the sync / sign-out buttons below the list).
  final bool busy;
  const _DeviceTile({required this.device, this.onRemove, this.busy = false});

  @override
  Widget build(BuildContext context) {
    final selfLabel = TranslationService.translate(
      context,
      'account_sync_this_device',
    );
    final trailing = device.isSelf
        ? _selfBadge(context, selfLabel)
        : _removeButton(context);
    final tile = Container(
      margin: const EdgeInsets.symmetric(vertical: AppDesign.spacingXs),
      padding: const EdgeInsets.all(AppDesign.spacingMd),
      decoration: accountSyncCardDecoration(context),
      child: Row(
        children: [
          _syncIconBadge(context, _deviceIcon(device.name)),
          const SizedBox(width: AppDesign.spacingMd),
          Expanded(
            child: Text(
              device.name,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppDesign.spacingSm),
            trailing,
          ],
        ],
      ),
    );
    // The current device is a purely informational row: merge its label for
    // assistive tech. Other devices carry an interactive "remove" button, so
    // keep their natural semantics (excluding them would hide the button).
    if (device.isSelf) {
      return Semantics(
        label: '${device.name}, $selfLabel',
        excludeSemantics: true,
        child: tile,
      );
    }
    return tile;
  }

  Widget? _removeButton(BuildContext context) {
    if (onRemove == null) return null;
    final label = TranslationService.translate(
      context,
      'account_sync_remove_device_button',
    );
    // The visible label is just "Remove"; give assistive tech the device name too.
    return Semantics(
      button: true,
      enabled: !busy,
      label: '$label, ${device.name}',
      child: ExcludeSemantics(
        child: IconButton(
          onPressed: busy ? null : onRemove,
          icon: const Icon(Icons.link_off),
          tooltip: label,
          color: Theme.of(context).colorScheme.error,
        ),
      ),
    );
  }

  /// Primary-tinted pill marking the current device.
  Widget _selfBadge(BuildContext context, String label) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDesign.spacingSm,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: cs.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppDesign.radiusRound),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: cs.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
