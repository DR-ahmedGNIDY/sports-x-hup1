import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/application/session_controller.dart';
import '../../features/auth/domain/entities/user_role.dart';
import '../../features/coach/application/coach_providers.dart';
import '../../features/coach/domain/coach_models.dart' show CoachPermission;
import '../../features/coach/presentation/club_context_gate.dart';
import '../../features/club/application/club_profile_controller.dart';
import '../../features/player/application/player_profile_controller.dart';
import '../../l10n/generated/app_localizations.dart';
import '../locale/language_toggle_button.dart';
import '../../features/notifications/presentation/shared/notification_bell.dart';
import '../navigation/app_branches.dart';
import '../navigation/external_store.dart';
import '../theme/app_blur.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_radius.dart';
import '../theme/app_theme.dart';
import '../theme/app_spacing.dart';
import '../theme/theme_mode_provider.dart';
import '../utils/app_haptics.dart';
import '../utils/app_image.dart';
import '../utils/app_install.dart';
import '../utils/breakpoints.dart';
import 'app_logo.dart';
import 'branded_app_bar_title.dart';
import 'mobile/app_scaffold_mobile.dart';
import 'mobile/app_sheet.dart';

/// Persistent chrome mounted by the router's `StatefulShellRoute` around
/// every authenticated app page — desktop sidebar + top bar, or mobile top
/// bar + bottom nav.
///
/// [navigationShell] both renders the branch stacks (as an `IndexedStack`, so
/// every tab keeps its state and scroll position) and reports which branch is
/// active, so the navigation UI never has to infer the selected tab by
/// string-matching the current path the way it used to.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppBreakpoints.isDesktop(context)
        ? _DesktopShell(navigationShell: navigationShell)
        : _MobileShell(navigationShell: navigationShell);
  }
}

/// Switches to the branch at [index], or — when it is already the active one
/// — returns it to its root and scrolls [scrollController] back to the top.
///
/// Re-tapping the selected tab doing nothing is one of those small absences
/// that makes an app feel inert; every phone app treats it as "take me back
/// to the start of this section".
///
/// [scrollController] is the branch's own controller, passed in rather than
/// looked up: the shell installs it *below* itself (see
/// [_MobileShellState._scrollControllers]), so a `PrimaryScrollController.of`
/// from here would search upwards past it and find nothing. Desktop has no
/// per-branch controller and passes null.
void _selectBranch(
  BuildContext context,
  StatefulNavigationShell navigationShell,
  int index, {
  ScrollController? scrollController,
}) {
  // The store moved to the website; its tab is a link out, not a section.
  if (index == AppBranch.store.index) {
    AppHaptics.selection();
    openExternalStore(context);
    return;
  }

  // The lightest feedback in the vocabulary: switching tabs is the most
  // frequent gesture in the app, and anything stronger turns routine
  // navigation into a series of thuds.
  AppHaptics.selection();

  final isReselect = index == navigationShell.currentIndex;
  navigationShell.goBranch(index, initialLocation: isReselect);

  if (!isReselect) return;
  if (scrollController == null || !scrollController.hasClients) return;
  scrollController.animateTo(
    0,
    duration: AppMotion.slow,
    curve: AppMotion.enter,
  );
}

// ---------------------------------------------------------------------------
// Desktop
// ---------------------------------------------------------------------------

class _DesktopShell extends ConsumerWidget {
  const _DesktopShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(sessionControllerProvider).user?.role;

    return Scaffold(
      body: Row(
        children: [
          _Sidebar(role: role, navigationShell: navigationShell),
          Expanded(
            child: Column(
              children: [
                const _TopBar(),
                Expanded(child: navigationShell),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Desktop sidebar order. A Club's Community entry deliberately sits below
/// Players (the Club Experience 2.0 brief is explicit that Community must not
/// outrank Players in a Club's navigation); everyone else keeps the original
/// order. Add Player and Edit Profile aren't listed — they're already
/// reachable from the screens that own them.
List<AppBranch> _sidebarBranchesFor(UserRole? role) => switch (role) {
  UserRole.club => const [
    AppBranch.home,
    AppBranch.clubProfile,
    AppBranch.clubPlayers,
    AppBranch.clubGroups,
    AppBranch.clubTournaments,
    AppBranch.clubSubscriptions,
    AppBranch.clubPayments,
    AppBranch.clubTreasury,
    AppBranch.clubCoaches,
    AppBranch.calendar,
    AppBranch.search,
    AppBranch.savedPlayers,
    AppBranch.community,
    AppBranch.store,
    AppBranch.settings,
  ],
  // Same call as the bottom tabs: Skills lives inside the Profile page,
  // so the sidebar offers Search instead.
  UserRole.player => const [
    AppBranch.home,
    AppBranch.community,
    AppBranch.playerProfile,
    AppBranch.playerTournaments,
    AppBranch.playerAttendance,
    AppBranch.playerSubscription,
    AppBranch.search,
    AppBranch.store,
    AppBranch.settings,
  ],
  UserRole.coach => const [
    AppBranch.home,
    AppBranch.coachProfile,
    AppBranch.coachClubs,
    AppBranch.calendar,
    AppBranch.clubPlayers,
    AppBranch.clubGroups,
    AppBranch.clubPayments,
    AppBranch.clubTournaments,
    AppBranch.clubInvitations,
    AppBranch.clubProfile,
    AppBranch.search,
    AppBranch.community,
    AppBranch.store,
    AppBranch.settings,
  ],
  UserRole.admin => const [
    AppBranch.adminOverview,
    AppBranch.adminUsers,
    AppBranch.adminPlayersClubs,
    AppBranch.adminStore,
    AppBranch.adminSiteSettings,
    AppBranch.settings,
  ],
  null => const [
    AppBranch.home,
    AppBranch.community,
    AppBranch.store,
    AppBranch.settings,
  ],
};

/// Drops what this account may not open: a coach sees the payments entry
/// only at a club that lets them record payments.
List<AppBranch> _allowed(WidgetRef ref, List<AppBranch> branches) {
  final payments = ref.watch(
    clubPermissionProvider(CoachPermission.recordPayments),
  );
  return [
    for (final branch in branches)
      if (branch != AppBranch.clubPayments || payments) branch,
  ];
}

/// The desktop sidebar. Black in both themes — it is the brand's anchor on
/// the page — so it renders under the dark theme whatever the app is in.
/// Only the selected item follows the app's theme: a white pill in light
/// mode, a soft grey wash in dark mode.
class _Sidebar extends ConsumerWidget {
  const _Sidebar({required this.role, required this.navigationShell});

  final UserRole? role;
  final StatefulNavigationShell navigationShell;

  /// Below this viewport height the promo card would squeeze the nav list,
  /// so it steps aside.
  static const double _promoMinViewportHeight = 760;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final appIsDark = Theme.of(context).brightness == Brightness.dark;
    final clubName = role == UserRole.club
        ? ref.watch(clubProfileControllerProvider).valueOrNull?.name?.trim()
        : null;
    final showPromo =
        MediaQuery.sizeOf(context).height >= _promoMinViewportHeight;

    return Theme(
      data: AppTheme.dark,
      child: Material(
        color: AppColors.black,
        child: SizedBox(
          width: 264,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                child: Column(
                  children: [
                    const AppLogo(height: 40, onDark: true),
                    if (clubName != null && clubName.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        clubName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    // Which club a coach is working for, and the switch.
                    if (role == UserRole.coach) ...[
                      const SizedBox(height: AppSpacing.sm),
                      const ActiveClubSwitcher(),
                    ],
                    const SizedBox(height: AppSpacing.xs),
                    const Text(
                      'SPORTS CLUB',
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        color: AppColors.greyLight,
                        fontSize: 9,
                        letterSpacing: 2.4,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    for (final branch in _allowed(
                      ref,
                      _sidebarBranchesFor(role),
                    ))
                      _SidebarItem(
                        icon: navigationShell.currentIndex == branch.index
                            ? branch.selectedIcon
                            : branch.icon,
                        label: branch.label(l10n),
                        selected: navigationShell.currentIndex == branch.index,
                        appIsDark: appIsDark,
                        onTap: () => _selectBranch(
                          context,
                          navigationShell,
                          branch.index,
                        ),
                      ),
                  ],
                ),
              ),
              if (showPromo)
                const Padding(
                  padding: EdgeInsets.fromLTRB(12, 12, 12, 0),
                  child: _SidebarPromoCard(),
                ),
              Padding(
                padding: const EdgeInsets.all(12),
                // A guest reaches this shell through the storefront, which
                // is open to everyone. Offering them "sign out" is nonsense
                // and, worse, the one thing they cannot do — so the same
                // slot offers the way in instead.
                child: role == null
                    ? _SidebarLogoutButton(
                        label: l10n.authLogIn,
                        icon: Icons.login_outlined,
                        onTap: () => context.go('/login'),
                      )
                    : _SidebarLogoutButton(
                        label: l10n.logoutTooltip,
                        onTap: () => ref
                            .read(sessionControllerProvider.notifier)
                            .logout(),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.appIsDark,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool appIsDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.sm);
    final foreground = selected && !appIsDark
        ? AppColors.onMint
        : AppColors.white.withValues(alpha: selected ? 1 : 0.82);

    final BoxDecoration? decoration;
    if (!selected) {
      decoration = null;
    } else if (appIsDark) {
      decoration = BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: AlignmentDirectional.centerEnd,
          end: AlignmentDirectional.centerStart,
          colors: [
            AppColors.mint.withValues(alpha: 0.38),
            AppColors.mint.withValues(alpha: 0.08),
          ],
        ),
      );
    } else {
      decoration = BoxDecoration(color: AppColors.mint, borderRadius: radius);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: AnimatedContainer(
              duration: AppMotion.fast,
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: decoration,
              child: Row(
                children: [
                  Icon(icon, size: 24, color: foreground),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: foreground,
                        fontSize: 15,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The brand card above Log out: the sidebar photograph with the slogan.
/// Decorative — it carries no action of its own.
class _SidebarPromoCard extends StatelessWidget {
  const _SidebarPromoCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      height: 270,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.1)),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/sidebar_promo.jpg',
            fit: BoxFit.cover,
            alignment: const Alignment(0, -0.2),
            excludeFromSemantics: true,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.black.withValues(alpha: 0.2),
                  AppColors.black.withValues(alpha: 0.1),
                  AppColors.black.withValues(alpha: 0.9),
                ],
                stops: const [0, 0.4, 1],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.sidebarPromoText,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    height: 1.45,
                  ),
                ),
                const Spacer(),
                const Center(child: AppLogo(height: 22, onDark: true)),
                const SizedBox(height: AppSpacing.md),
                Container(
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(color: AppColors.white, width: 1.2),
                  ),
                  child: Text(
                    l10n.sidebarPromoAction,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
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

class _SidebarLogoutButton extends StatelessWidget {
  const _SidebarLogoutButton({
    required this.label,
    required this.onTap,
    this.icon = Icons.logout_outlined,
  });

  final String label;
  final VoidCallback onTap;

  /// The slot is shared with a guest's "sign in", which points the other
  /// way — so the icon travels with the label rather than being fixed here.
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.md);
    return Material(
      color: AppColors.white.withValues(alpha: 0.06),
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: SizedBox(
          height: 52,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(icon, color: AppColors.white),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final l10n = AppLocalizations.of(context)!;

    return AppBar(
      automaticallyImplyLeading: false,
      title: const _UserIdentity(),
      actions: [
        // First in the row: the one action here whose content changes
        // without the user doing anything.
        const NotificationBell(),
        IconButton(
          tooltip: l10n.themeToggleTooltip,
          onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
          icon: Icon(themeModeToggleIcon(themeMode)),
        ),
        // Log out lives at the foot of the sidebar.
        const LanguageToggleButton(),
        const SizedBox(width: AppSpacing.sm),
      ],
    );
  }
}

/// Small avatar + first name, sourced from the role-appropriate profile when
/// one is available (Player photo/name, Club logo/name); falls back to the
/// account email — and to an initials avatar — when no profile photo exists
/// yet.
class _UserIdentity extends ConsumerWidget {
  const _UserIdentity({this.showName = true, this.radius = 16});

  final bool showName;
  final double radius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionControllerProvider).user;
    final email = user?.email ?? '';

    String? photoUrl;
    String displayName;
    // `valueOrNull` throughout, never `value` — the latter *rethrows* an
    // AsyncError instead of answering null.
    //
    // This widget is the avatar inside the bottom bar's account slot, so a
    // profile request that failed — an expired token, a dropped connection,
    // a slow server — threw while building the bar, and the Column holding
    // every tab went down with it. The reported symptom was the navigation
    // buttons vanishing at random, which is exactly what an intermittent
    // request failure looks like from the outside.
    //
    // The fallbacks below already handle a missing profile: the account
    // shows the signed-in email and a generic avatar. There was never a
    // reason for a failed side request to cost more than that.
    switch (user?.role) {
      case UserRole.player:
        final profile = ref.watch(playerProfileControllerProvider).valueOrNull;
        photoUrl = profile?.profilePhoto?.secureUrl;
        displayName = (profile?.firstName?.isNotEmpty ?? false)
            ? profile!.firstName!
            : email;
      case UserRole.club:
        final profile = ref.watch(clubProfileControllerProvider).valueOrNull;
        photoUrl = profile?.logoUrl;
        displayName = (profile?.name?.isNotEmpty ?? false)
            ? profile!.name!
            : email;
      case UserRole.coach:
        final profile = ref.watch(myCoachProfileProvider).valueOrNull;
        photoUrl = profile?.profilePhotoUrl;
        displayName = (profile?.firstName?.isNotEmpty ?? false)
            ? profile!.firstName!
            : email;
      case UserRole.admin:
      case null:
        displayName = email;
    }

    final initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';
    final avatar = CircleAvatar(
      radius: radius,
      backgroundImage: photoUrl != null
          ? appImageProvider(
              photoUrl,
              context: context,
              decodeWidth: AppImageSize.avatarLarge,
            )
          : null,
      child: photoUrl == null
          ? Text(initial, style: TextStyle(fontSize: radius * 0.9))
          : null,
    );

    if (!showName) return avatar;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        avatar,
        const SizedBox(width: AppSpacing.sm + 2),
        Flexible(child: Text(displayName, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Mobile
// ---------------------------------------------------------------------------

class _MobileShell extends ConsumerStatefulWidget {
  const _MobileShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<_MobileShell> createState() => _MobileShellState();
}

class _MobileShellState extends ConsumerState<_MobileShell> {
  /// One controller per branch, so "scroll this tab to the top" means *this*
  /// tab and not whichever list happened to attach last. Branch stacks all
  /// stay mounted inside the shell's IndexedStack, so a single shared
  /// controller would end up with several attached positions at once.
  late final List<ScrollController> _scrollControllers = List.generate(
    AppBranch.values.length,
    (_) => ScrollController(),
  );

  @override
  void dispose() {
    for (final controller in _scrollControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _openAccountSheet(List<AppBranch> overflow) {
    final l10n = AppLocalizations.of(context)!;
    AppSheet.show<void>(
      context: context,
      builder: (sheetContext) => _AccountSheet(
        branches: overflow,
        l10n: l10n,
        onSelect: (branch) {
          Navigator.of(sheetContext).pop();
          _selectBranch(
            context,
            widget.navigationShell,
            branch.index,
            scrollController: _scrollControllers[branch.index],
          );
        },
        onLogout: () {
          Navigator.of(sheetContext).pop();
          ref.read(sessionControllerProvider.notifier).logout();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final role = ref.watch(sessionControllerProvider).user?.role;
    final tabs = tabBranchesFor(role);
    final overflow = _allowed(ref, overflowBranchesFor(role));

    final path = GoRouterState.of(context).uri.path;
    final meta = routeMetaFor(path);
    final currentIndex = widget.navigationShell.currentIndex;

    // The account slot counts as selected whenever the active branch is one
    // of the screens that lives behind it — otherwise opening Settings from
    // the sheet would leave Home looking like the current tab.
    final selectedTab = tabs.indexWhere((b) => b.index == currentIndex);
    final isOverflowActive = selectedTab == -1;

    // A migrated screen draws its own collapsing, blurred bar (see
    // AppScaffoldMobile), so the shell stands down and lets its content run
    // edge to edge under the tab bar. Screens that haven't moved over yet
    // keep the fixed bar below.
    final ownsChrome = meta?.ownsChrome ?? false;

    return Scaffold(
      extendBody: ownsChrome,
      appBar: ownsChrome
          ? null
          : _MobileAppBar(
              meta: meta,
              onBack: meta?.parentPath == null
                  ? null
                  : () => context.go(meta!.parentPath!),
            ),
      body: _EdgeSwipeBack(
        onBack: meta?.parentPath == null
            ? null
            : () => context.go(meta!.parentPath!),
        child: PrimaryScrollController(
          controller: _scrollControllers[currentIndex],
          child: widget.navigationShell,
        ),
      ),
      // The storefront brings its own bottom bar (see StoreScaffold), so the
      // shell stands down there the way it already does for the app bar
      // above — otherwise a phone shows two bottom bars stacked.
      bottomNavigationBar: (meta?.ownsBottomBar ?? false)
          ? null
          : _MobileTabBar(
              tabs: tabs,
              l10n: l10n,
              translucent: ownsChrome,
              selectedTab: isOverflowActive ? null : selectedTab,
              onSelect: (index) => _selectBranch(
                context,
                widget.navigationShell,
                tabs[index].index,
                scrollController: _scrollControllers[tabs[index].index],
              ),
              accountSlot: overflow.isEmpty
                  ? null
                  : _AccountTabSlot(
                      selected: isOverflowActive,
                      label: l10n.moreNavLabel,
                      onTap: () => _openAccountSheet(overflow),
                    ),
            ),
    );
  }
}

/// Swiping in from the leading edge goes back, the way it does in every
/// phone app. [onBack] is the same action the app bar's back button runs;
/// `null` on a screen that has nowhere to go back to, which also removes the
/// gesture entirely rather than leaving a dead zone.
///
/// The detector is a narrow strip rather than the whole screen on purpose: a
/// full-width horizontal drag listener would fight every carousel, slider and
/// swipeable row on the page for the same gesture. Twenty-four logical pixels
/// is what the platforms themselves reserve.
class _EdgeSwipeBack extends StatelessWidget {
  const _EdgeSwipeBack({required this.onBack, required this.child});

  final VoidCallback? onBack;
  final Widget child;

  /// Distance and speed a flick has to clear to count. Low enough to feel
  /// effortless, high enough that a hesitant thumb resting on the edge
  /// doesn't navigate.
  static const _minDistance = 48.0;
  static const _minVelocity = 200.0;

  @override
  Widget build(BuildContext context) {
    if (onBack == null) return child;

    // In RTL the leading edge is the right one, and "back" is a drag towards
    // the left — so both the strip's side and the expected sign flip. Reading
    // them off the same Directionality keeps the gesture and the app bar's
    // mirrored arrow pointing the same way.
    final sign = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    var travelled = 0.0;

    return Stack(
      children: [
        child,
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          width: 24,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragStart: (_) => travelled = 0,
            onHorizontalDragUpdate: (details) => travelled += details.delta.dx,
            onHorizontalDragEnd: (details) {
              final velocity = details.primaryVelocity ?? 0;
              if (travelled * sign > _minDistance ||
                  velocity * sign > _minVelocity) {
                onBack!();
              }
            },
          ),
        ),
      ],
    );
  }
}

/// The mobile top bar. Unlike the previous one — a fixed logo plus three
/// icon buttons, identical on every screen — this one names the screen you
/// are on and offers a way back out of it. The logo appears only on Home,
/// the way a phone app puts its wordmark on the first tab and a screen name
/// on every other; the theme/language/logout controls moved into the account
/// sheet, where a phone app keeps them.
class _MobileAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _MobileAppBar({required this.meta, required this.onBack});

  final AppRouteMeta? meta;
  final VoidCallback? onBack;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = meta?.title;

    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: onBack == null ? null : 0,
      leading: onBack == null
          ? null
          : IconButton(
              tooltip: l10n.backLabel,
              onPressed: onBack,
              // Mirrors itself in RTL — the one place a back arrow must not
              // be a fixed glyph.
              icon: const Icon(Icons.arrow_back),
            ),
      title: BrandedAppBarTitle(title: title?.call(l10n)),
      actions: const [NotificationBell()],
    );
  }
}

/// The bottom tab bar. Hand-built rather than a `NavigationBar` because the
/// account slot isn't a destination — it opens a sheet — and because the
/// filled/outlined icon swap and the press feedback below are what separate a
/// tab bar that feels like an app from one that feels like a row of links.
class _MobileTabBar extends StatelessWidget {
  const _MobileTabBar({
    required this.tabs,
    required this.l10n,
    required this.translucent,
    required this.selectedTab,
    required this.onSelect,
    required this.accountSlot,
  });

  final List<AppBranch> tabs;
  final AppLocalizations l10n;

  /// Blurs and lets content show through, but only on screens that scroll
  /// their content underneath it. On a screen that stops at the bar, a
  /// translucent bar has nothing to reveal and just looks washed out.
  final bool translucent;

  /// `null` while a screen behind the account slot is showing.
  final int? selectedTab;
  final ValueChanged<int> onSelect;
  final Widget? accountSlot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bar = SafeArea(
      top: false,
      child: SizedBox(
        height: AppScaffoldMobile.tabBarHeight,
        // The bar is a fixed height, so its labels cannot be. At the system
        // maximum of 2x on a 320px phone this overflowed by 5 pixels —
        // measured, not guessed. Clamping the label is the standard trade
        // both platforms make for a tab bar and the right one here: the icon
        // carries the same meaning at any size, the Semantics label is read
        // aloud at any size, and the alternative is a navigation bar eating a
        // third of a small screen. Only this subtree is clamped; nothing else
        // in the app is.
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: Row(
            children: [
              for (var i = 0; i < tabs.length; i++)
                Expanded(
                  child: _TabSlot(
                    icon: selectedTab == i
                        ? tabs[i].selectedIcon
                        : tabs[i].icon,
                    label: tabs[i].label(l10n),
                    selected: selectedTab == i,
                    onTap: () => onSelect(i),
                  ),
                ),
              if (accountSlot != null) Expanded(child: accountSlot!),
            ],
          ),
        ),
      ),
    );

    // Material either way — the tab slots' ink and the bar's own hairline
    // both need one — but only translucent where content runs underneath.
    return Material(
      color: translucent ? Colors.transparent : theme.colorScheme.surface,
      child: translucent
          ? BlurredSurface(color: theme.colorScheme.surface, child: bar)
          : bar,
    );
  }
}

/// One tab. Scales down slightly while held — the only feedback a flat icon
/// can give that a finger actually landed on it, and its absence is a large
/// part of why a web app feels unresponsive to touch.
class _TabSlot extends StatefulWidget {
  const _TabSlot({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_TabSlot> createState() => _TabSlotState();
}

class _TabSlotState extends State<_TabSlot> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = widget.selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        // Both animations below collapse to nothing when the platform asks
        // for reduced motion. The press scale and the icon cross-fade were
        // added here without that check; the page transitions had it from
        // the start, and a setting that silences one and not the other is
        // worse than either answer applied consistently.
        child: AnimatedScale(
          scale: _pressed ? 0.9 : 1,
          duration: reduceMotion ? Duration.zero : AppMotion.fast,
          curve: AppMotion.enter,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedSwitcher(
                duration: reduceMotion ? Duration.zero : AppMotion.fast,
                child: Icon(
                  widget.icon,
                  key: ValueKey((widget.icon, widget.selected)),
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: color,
                  fontSize: 11,
                  fontWeight: widget.selected
                      ? FontWeight.w600
                      : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The last tab slot: the user's own avatar rather than a "…" glyph, so the
/// account sheet is where you'd expect an account to be.
class _AccountTabSlot extends StatelessWidget {
  const _AccountTabSlot({
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? color : Colors.transparent,
                  width: 2,
                ),
              ),
              // No badge here. The count used to ride on this avatar, back
              // when the account sheet was the only way to reach
              // Notifications. The header bell is now that affordance, and
              // two badges for one number would have the user checking
              // whichever they noticed first and wondering why the other
              // agreed.
              child: const _UserIdentity(showName: false, radius: 11),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: color,
                fontSize: 11,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What the account slot opens: who you're signed in as, the screens that
/// didn't earn a permanent tab, the app-wide toggles that used to occupy the
/// top bar on every single screen, and a clearly separated way out.
class _AccountSheet extends StatelessWidget {
  const _AccountSheet({
    required this.branches,
    required this.l10n,
    required this.onSelect,
    required this.onLogout,
  });

  final List<AppBranch> branches;
  final AppLocalizations l10n;
  final ValueChanged<AppBranch> onSelect;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      // Scrolls: a club's list is taller than a small phone, and signing out
      // is the last row.
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                0,
                AppSpacing.xl,
                AppSpacing.lg,
              ),
              child: Row(children: [_UserIdentity(radius: 22)]),
            ),
            const Divider(height: 1),
            for (final branch in branches)
              ListTile(
                leading: Icon(branch.icon),
                title: Text(branch.label(l10n)),
                onTap: () => onSelect(branch),
              ),
            const _ThemeAndLanguageRow(),
            const _InstallAppRow(),
            const Divider(height: 1),
            ListTile(
              leading: Icon(
                Icons.logout_outlined,
                color: theme.colorScheme.error,
              ),
              title: Text(
                l10n.logoutTooltip,
                style: TextStyle(color: theme.colorScheme.error),
              ),
              onTap: onLogout,
            ),
          ],
        ),
      ),
    );
  }
}

/// Offers to install the app, but only where that means something.
///
/// Chromium hands over a prompt that installs in one tap. Safari hands over
/// nothing — an iOS install is a manual Share-sheet action — so there the row
/// opens the three steps instead. Everywhere else, and once the app is
/// already installed, the row isn't there at all: a row that does nothing is
/// worse than no row.
class _InstallAppRow extends StatelessWidget {
  const _InstallAppRow();

  @override
  Widget build(BuildContext context) {
    final offer = installOffer();
    if (offer == InstallOffer.none) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      leading: const Icon(Icons.install_mobile_outlined),
      title: Text(l10n.installAppLabel),
      onTap: () {
        // Called straight from the tap, with no await before it: the browser
        // only accepts the prompt from inside a user gesture.
        if (offer == InstallOffer.prompt) {
          promptInstall();
          return;
        }
        AppSheet.show<void>(
          context: context,
          title: l10n.installAppIosTitle,
          builder: (_) => _IosInstallSteps(l10n: l10n),
        );
      },
    );
  }
}

class _IosInstallSteps extends StatelessWidget {
  const _IosInstallSteps({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final steps = [
      (Icons.ios_share, l10n.installAppIosStep1),
      (Icons.add_box_outlined, l10n.installAppIosStep2),
      (Icons.check_circle_outline, l10n.installAppIosStep3),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (icon, text) in steps)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 20),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: Text(text)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ThemeAndLanguageRow extends ConsumerWidget {
  const _ThemeAndLanguageRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final l10n = AppLocalizations.of(context)!;

    return ListTile(
      leading: Icon(themeModeToggleIcon(themeMode)),
      title: Text(l10n.themeToggleTooltip),
      trailing: const LanguageToggleButton(),
      onTap: () => ref.read(themeModeProvider.notifier).toggle(),
    );
  }
}
