import 'package:flutter/material.dart';

import '../../features/auth/domain/entities/user_role.dart';
import '../../l10n/generated/app_localizations.dart';

/// One navigation branch of the authenticated app — a `StatefulShellBranch`
/// in the router, and (for the ones a given role surfaces) a tab in the
/// bottom navigation.
///
/// Every authenticated route belongs to exactly one branch, and each branch
/// keeps its own [Navigator] and its own scroll position: switching tabs
/// returns you to what you were looking at instead of rebuilding the screen
/// from scratch. That retention is the single change that most makes
/// navigation feel like an app rather than a series of page loads.
///
/// **The declaration order here is the branch order in the router**, and
/// `StatefulNavigationShell.currentIndex` indexes into it — `app_router.dart`
/// builds its branch list by mapping over [AppBranch.values], and asserts the
/// two stay aligned. Don't reorder casually.
enum AppBranch {
  home(
    rootPath: '/dashboard',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home,
  ),
  playerProfile(
    rootPath: '/player/preview',
    icon: Icons.badge_outlined,
    selectedIcon: Icons.badge,
  ),
  playerSkills(
    rootPath: '/player/skills',
    icon: Icons.sports_soccer_outlined,
    selectedIcon: Icons.sports_soccer,
  ),
  playerInvitations(
    rootPath: '/player/invitations',
    icon: Icons.mail_outline,
    selectedIcon: Icons.mail,
  ),
  // The club's published tournaments, read-only.
  playerTournaments(
    rootPath: '/player/tournaments',
    icon: Icons.emoji_events_outlined,
    selectedIcon: Icons.emoji_events,
  ),
  // The player's own training attendance.
  playerAttendance(
    rootPath: '/player/attendance',
    icon: Icons.fact_check_outlined,
    selectedIcon: Icons.fact_check,
  ),
  // The player's own academy subscription.
  playerSubscription(
    rootPath: '/player/subscription',
    icon: Icons.card_membership_outlined,
    selectedIcon: Icons.card_membership,
  ),
  clubProfile(
    rootPath: '/club/preview',
    icon: Icons.shield_outlined,
    selectedIcon: Icons.shield,
  ),
  clubPlayers(
    rootPath: '/club/players',
    icon: Icons.groups_outlined,
    selectedIcon: Icons.groups,
  ),
  clubInvitations(
    rootPath: '/club/invitations',
    icon: Icons.mail_outline,
    selectedIcon: Icons.mail,
  ),
  // The club's tournaments (the club, and coaches it lets manage them).
  clubTournaments(
    rootPath: '/club/tournaments',
    icon: Icons.emoji_events_outlined,
    selectedIcon: Icons.emoji_events,
  ),
  // Training groups and their attendance (the club and its coaches).
  clubGroups(
    rootPath: '/club/groups',
    icon: Icons.fact_check_outlined,
    selectedIcon: Icons.fact_check,
  ),
  // Players' academy subscriptions and payments (club account only).
  clubSubscriptions(
    rootPath: '/club/subscriptions',
    icon: Icons.card_membership_outlined,
    selectedIcon: Icons.card_membership,
  ),
  // What came in, who still owes, and receipts (the club, and coaches it
  // lets record payments).
  clubPayments(
    rootPath: '/club/payments',
    icon: Icons.payments_outlined,
    selectedIcon: Icons.payments,
  ),
  // The club's money in and out (club account only).
  clubTreasury(
    rootPath: '/club/treasury',
    icon: Icons.account_balance_wallet_outlined,
    selectedIcon: Icons.account_balance_wallet,
  ),
  // A club's coaching staff and their permissions (club account only).
  clubCoaches(
    rootPath: '/club/coaches',
    icon: Icons.sports_outlined,
    selectedIcon: Icons.sports,
  ),
  // The coach's CV.
  coachProfile(
    rootPath: '/coach/preview',
    icon: Icons.assignment_ind_outlined,
    selectedIcon: Icons.assignment_ind,
  ),
  // The coach's clubs, the active-club switch, and club↔coach invitations.
  coachClubs(
    rootPath: '/coach/clubs',
    icon: Icons.shield_outlined,
    selectedIcon: Icons.shield,
  ),
  search(
    rootPath: '/search',
    icon: Icons.search_outlined,
    selectedIcon: Icons.search,
  ),
  savedPlayers(
    rootPath: '/saved-players',
    icon: Icons.bookmark_outline,
    selectedIcon: Icons.bookmark,
  ),
  community(
    rootPath: '/community',
    icon: Icons.groups_2_outlined,
    selectedIcon: Icons.groups_2,
  ),
  // Admin's two screens are separate branches rather than one, so both keep
  // the sidebar row they had before the shell became stateful — they are
  // peers, not a screen and its detail.
  store(
    rootPath: '/store',
    icon: Icons.storefront_outlined,
    selectedIcon: Icons.storefront,
  ),
  calendar(
    rootPath: '/calendar',
    icon: Icons.calendar_month_outlined,
    selectedIcon: Icons.calendar_month,
  ),
  adminOverview(
    rootPath: '/admin/overview',
    icon: Icons.insights_outlined,
    selectedIcon: Icons.insights,
  ),
  adminUsers(
    rootPath: '/admin/users',
    icon: Icons.people_outline,
    selectedIcon: Icons.people,
  ),
  adminPlayersClubs(
    rootPath: '/admin/players-clubs',
    icon: Icons.manage_accounts_outlined,
    selectedIcon: Icons.manage_accounts,
  ),
  adminStore(
    rootPath: '/admin/store',
    icon: Icons.storefront_outlined,
    selectedIcon: Icons.storefront,
  ),
  adminSiteSettings(
    rootPath: '/admin/site-settings',
    icon: Icons.language_outlined,
    selectedIcon: Icons.language,
  ),
  notifications(
    rootPath: '/notifications',
    icon: Icons.notifications_none,
    selectedIcon: Icons.notifications,
  ),
  settings(
    rootPath: '/settings',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
  );

  const AppBranch({
    required this.rootPath,
    required this.icon,
    required this.selectedIcon,
  });

  /// Where tapping this branch's tab lands, and where its "up" navigation
  /// bottoms out.
  final String rootPath;

  /// Shown when the tab is not selected. The filled [selectedIcon] takes
  /// over when it is — the weight change is what reads as "you are here"
  /// before the color does.
  final IconData icon;
  final IconData selectedIcon;

  String label(AppLocalizations l10n) => switch (this) {
    home => l10n.marketingNavHome,
    playerProfile => l10n.dashboardMyProfile,
    playerSkills => l10n.skillsSectionTitle,
    playerInvitations => l10n.invitationsTitle,
    playerAttendance => l10n.myAttendanceTitle,
    clubGroups => l10n.groupsTitle,
    playerSubscription => l10n.mySubscriptionTitle,
    playerTournaments => l10n.tournamentsTitle,
    clubTournaments => l10n.tournamentsTitle,
    clubProfile => l10n.dashboardMyClub,
    clubPlayers => l10n.clubPlayersTitle,
    clubInvitations => l10n.invitationsTitle,
    clubCoaches => l10n.clubCoachesTitle,
    clubSubscriptions => l10n.subscriptionsTitle,
    clubPayments => l10n.paymentsTitle,
    clubTreasury => l10n.treasuryTitle,
    coachProfile => l10n.coachMyCvNav,
    coachClubs => l10n.coachMyClubsTitle,
    search => l10n.mobileSearchNavLabel,
    savedPlayers => l10n.dashboardSavedPlayers,
    community => l10n.communityNavLabel,
    store => l10n.storeNavLabel,
    calendar => l10n.calendarNavLabel,
    adminOverview => l10n.dashboardAdminOverview,
    adminUsers => l10n.dashboardAdminUsers,
    adminPlayersClubs => l10n.dashboardAdminPlayersClubs,
    adminStore => l10n.dashboardAdminStore,
    adminSiteSettings => l10n.dashboardAdminSiteSettings,
    notifications => l10n.notificationsTitle,
    settings => l10n.dashboardNavSettings,
  };
}

/// What the app bar shows for one route, and where its back button goes.
class AppRouteMeta {
  const AppRouteMeta({
    required this.title,
    this.parentPath,
    this.ownsChrome = false,
    this.ownsBottomBar = false,
  });

  /// `true` on a screen that draws its own bottom navigation, so the shell
  /// renders none. Separate from [ownsChrome] because owning the top bar and
  /// owning the bottom one are independent: a migrated screen draws its own
  /// app bar but still wants the shell's tabs beneath it.
  ///
  /// Only the storefront sets this. It is a shop with its own navigation —
  /// shop, bag, search, orders — and stacking the app's tabs underneath gave
  /// a phone two bottom bars, one above the other.
  final bool ownsBottomBar;

  /// `true` once the screen has moved to `AppScaffoldMobile` and draws its own
  /// collapsing, blurred app bar. The shell then stands down: it renders no
  /// app bar of its own, and lets content scroll under the tab bar.
  ///
  /// Flipping this without migrating the screen leaves it with no app bar at
  /// all; migrating without flipping it leaves two. Both are silent rather
  /// than loud, which is why a test checks the two against each other.
  final bool ownsChrome;

  /// `null` on a branch root that shows the app logo instead of a title —
  /// only Home does, the way a phone app puts its wordmark on the first tab
  /// and a screen name on every other.
  final String Function(AppLocalizations l10n)? title;

  /// Set on a detail screen: the route its back button returns to. Detail
  /// screens navigate with `go` rather than `push` (a branch's routes are
  /// declared flat, so there is no navigator stack to pop), which means back
  /// has to be declared rather than inferred.
  final String? parentPath;
}

/// Static metadata for every authenticated route. Routes carrying a path
/// parameter are matched by [routeMetaFor] rather than by exact key.
final Map<String, AppRouteMeta> _routeMeta = {
  '/dashboard': const AppRouteMeta(title: null, ownsChrome: true),
  '/player/preview': AppRouteMeta(
    title: (l10n) => l10n.dashboardMyProfile,
    ownsChrome: true,
  ),
  '/player/edit': AppRouteMeta(
    title: (l10n) => l10n.dashboardEditProfile,
    parentPath: AppBranch.playerProfile.rootPath,
    ownsChrome: true,
  ),
  '/player/skills': AppRouteMeta(
    title: (l10n) => l10n.skillsSectionTitle,
    ownsChrome: true,
  ),
  '/player/traits': AppRouteMeta(
    title: (l10n) => l10n.traitsTitle,
    parentPath: AppBranch.playerSkills.rootPath,
    ownsChrome: true,
  ),
  '/player/invitations': AppRouteMeta(
    title: (l10n) => l10n.invitationsTitle,
    ownsChrome: true,
  ),
  '/club/preview': AppRouteMeta(
    title: (l10n) => l10n.dashboardMyClub,
    ownsChrome: true,
  ),
  '/club/edit': AppRouteMeta(
    title: (l10n) => l10n.dashboardEditClubProfile,
    parentPath: AppBranch.clubProfile.rootPath,
    ownsChrome: true,
  ),
  '/club/players': AppRouteMeta(
    title: (l10n) => l10n.clubPlayersTitle,
    ownsChrome: true,
  ),
  '/club/players/new': AppRouteMeta(
    title: (l10n) => l10n.clubPlayersAddPlayerLabel,
    parentPath: AppBranch.clubPlayers.rootPath,
    ownsChrome: true,
  ),
  '/club/invitations': AppRouteMeta(
    title: (l10n) => l10n.invitationsTitle,
    ownsChrome: true,
  ),
  '/club/coaches': AppRouteMeta(title: (l10n) => l10n.clubCoachesTitle),
  '/club/tournaments': AppRouteMeta(title: (l10n) => l10n.tournamentsTitle),
  '/club/tournaments/new': AppRouteMeta(
    title: (l10n) => l10n.tournamentNew,
    parentPath: AppBranch.clubTournaments.rootPath,
  ),
  '/player/tournaments': AppRouteMeta(title: (l10n) => l10n.tournamentsTitle),
  '/club/groups': AppRouteMeta(title: (l10n) => l10n.groupsTitle),
  '/club/groups/new': AppRouteMeta(
    title: (l10n) => l10n.groupNew,
    parentPath: AppBranch.clubGroups.rootPath,
  ),
  '/player/attendance': AppRouteMeta(title: (l10n) => l10n.myAttendanceTitle),
  '/club/subscriptions': AppRouteMeta(title: (l10n) => l10n.subscriptionsTitle),
  '/club/payments': AppRouteMeta(title: (l10n) => l10n.paymentsTitle),
  '/club/treasury': AppRouteMeta(title: (l10n) => l10n.treasuryTitle),
  '/club/treasury/months': AppRouteMeta(
    title: (l10n) => l10n.treasuryAllMonths,
    parentPath: AppBranch.clubTreasury.rootPath,
  ),
  '/player/subscription': AppRouteMeta(
    title: (l10n) => l10n.mySubscriptionTitle,
  ),
  '/coach/preview': AppRouteMeta(title: (l10n) => l10n.coachMyCvNav),
  '/coach/edit': AppRouteMeta(
    title: (l10n) => l10n.coachEditCv,
    parentPath: AppBranch.coachProfile.rootPath,
  ),
  '/coach/clubs': AppRouteMeta(title: (l10n) => l10n.coachMyClubsTitle),
  '/calendar': AppRouteMeta(
    title: (l10n) => l10n.calendarNavLabel,
    ownsChrome: true,
  ),
  '/search': AppRouteMeta(
    title: (l10n) => l10n.dashboardSearchPlayers,
    ownsChrome: true,
  ),
  '/saved-players': AppRouteMeta(
    title: (l10n) => l10n.dashboardSavedPlayers,
    ownsChrome: true,
  ),
  '/community': AppRouteMeta(title: (l10n) => l10n.communityNavLabel),
  '/admin/overview': AppRouteMeta(title: (l10n) => l10n.dashboardAdminOverview),
  '/admin/users': AppRouteMeta(title: (l10n) => l10n.dashboardAdminUsers),
  '/admin/players-clubs': AppRouteMeta(
    title: (l10n) => l10n.dashboardAdminPlayersClubs,
  ),
  '/admin/store': AppRouteMeta(title: (l10n) => l10n.dashboardAdminStore),
  '/admin/site-settings': AppRouteMeta(
    title: (l10n) => l10n.dashboardAdminSiteSettings,
  ),
  '/notifications': AppRouteMeta(
    title: (l10n) => l10n.notificationsTitle,
    ownsChrome: true,
  ),
  '/settings': AppRouteMeta(
    title: (l10n) => l10n.dashboardAccountSettings,
    ownsChrome: true,
  ),
};

/// Metadata for [path], or `null` if it isn't an authenticated app route
/// (the marketing site and the auth pages carry their own chrome).
AppRouteMeta? routeMetaFor(String path) {
  final exact = _routeMeta[path];
  if (exact != null) return exact;

  // The gallery's Settings preview borrows the real screen's metadata, so
  // what it renders is the real bar rather than an approximation of one.
  // Compiled out unless built with --dart-define=SXH_GALLERY=true.
  if (const bool.fromEnvironment('SXH_GALLERY') && path == '/dev/settings') {
    return _routeMeta['/settings'];
  }

  // The in-shell copies of the two public profile routes. They keep their
  // own Scaffold and AppBar — the same widget a signed-out visitor sees —
  // so the shell must stand down over them or the screen carries two bars.
  // No parentPath: the page's own back button pops the push that opened it,
  // which returns you wherever you actually came from rather than to a
  // fixed tab.
  if (path.startsWith('/search/players/') ||
      path.startsWith('/search/clubs/') ||
      path.startsWith('/search/coaches/')) {
    return const AppRouteMeta(title: null, ownsChrome: true);
  }

  if (path.startsWith('/calendar/')) {
    return AppRouteMeta(
      title: (l10n) => l10n.calendarNavLabel,
      parentPath: AppBranch.calendar.rootPath,
      ownsChrome: true,
    );
  }

  // The other parameterised routes in the shell.
  if (path.startsWith('/club/tournaments/')) {
    final editing = path.endsWith('/edit');
    return AppRouteMeta(
      title: (l10n) => editing ? l10n.tournamentEdit : l10n.tournamentsTitle,
      parentPath: editing
          ? path.substring(0, path.length - 5)
          : AppBranch.clubTournaments.rootPath,
    );
  }
  if (path.startsWith('/club/groups/')) {
    // /club/groups/:id, …/edit, …/sessions/:eventId
    final parts = path.split('/');
    final nested = parts.length > 4;
    return AppRouteMeta(
      title: (l10n) => !nested
          ? l10n.groupsTitle
          : parts[4] == 'edit'
          ? l10n.groupEdit
          : l10n.attendanceTitle,
      parentPath: nested
          ? '/club/groups/${parts[3]}'
          : AppBranch.clubGroups.rootPath,
    );
  }
  if (path.startsWith('/player/tournaments/')) {
    return AppRouteMeta(
      title: (l10n) => l10n.tournamentsTitle,
      parentPath: AppBranch.playerTournaments.rootPath,
    );
  }
  if (path.startsWith('/club/payments/')) {
    return AppRouteMeta(
      title: (l10n) => l10n.paymentsPlayerTitle,
      parentPath: AppBranch.clubPayments.rootPath,
    );
  }
  if (path.startsWith('/club/subscriptions/')) {
    return AppRouteMeta(
      title: (l10n) => l10n.subscriptionsTitle,
      parentPath: AppBranch.clubSubscriptions.rootPath,
    );
  }
  if (path.startsWith('/club/players/') && path.endsWith('/edit')) {
    return AppRouteMeta(
      title: (l10n) => l10n.clubPlayerEditTitle,
      parentPath: AppBranch.clubPlayers.rootPath,
      ownsChrome: true,
    );
  }

  // The store moved to the website; '/store' is only the page that links
  // out to it (see ExternalStorePage).
  if (path == '/store') {
    return AppRouteMeta(title: (l10n) => l10n.storeNavLabel);
  }
  return null;
}

/// The bottom-navigation tabs for [role], in order.
///
/// A Player gets Home, Profile, Search, Community; a Club gets Home, Club
/// Profile, Club Players, Calendar. Everything a role can reach but doesn't
/// need a permanent tab for lives in the account sheet behind the last slot
/// — **four** tabs beside that slot is the ceiling: a fifth overflows the
/// bar on a 320px phone at doubled text (see mobile_shell_test).
///
/// Traits is deliberately not a Player tab: it's already shown read-only
/// inside the Profile page (see `TraitsSection`), so a tab for it would be a
/// duplicate.
List<AppBranch> tabBranchesFor(UserRole? role) => switch (role) {
  // Search is an account-sheet entry rather than a fifth tab: Calendar took
  // the slot when the club calendar shipped, and four tabs beside the
  // account slot is the ceiling — a fifth overflows the bar outright at
  // 320px with doubled text, not merely truncating. A club reaches Search
  // daily but from a standing start (it is a task, not a place), whereas
  // the Calendar is the screen it opens to see what this week holds.
  UserRole.club => const [
    AppBranch.home,
    AppBranch.clubProfile,
    AppBranch.clubPlayers,
    AppBranch.calendar,
  ],
  // Skills is not a tab: it is already rendered in full inside the Profile
  // page (see SkillsSection), so a tab for it was a second door to one
  // room. Search took the slot — finding other players and clubs is the
  // thing a player could not do from anywhere at all. `/player/skills`
  // stays a route, reachable from the profile.
  UserRole.player => const [
    AppBranch.home,
    AppBranch.playerProfile,
    AppBranch.search,
    AppBranch.community,
  ],
  // A coach's daily screens: their CV, their clubs (and the switch between
  // them), and the active club's calendar. The rest of the club's screens
  // they may use sit in the account sheet.
  UserRole.coach => const [
    AppBranch.home,
    AppBranch.coachProfile,
    AppBranch.coachClubs,
    AppBranch.calendar,
  ],
  _ => const [AppBranch.home, AppBranch.community],
};

/// Branches [role] can reach that aren't tabs — listed in the account sheet.
List<AppBranch> overflowBranchesFor(UserRole? role) {
  final tabs = tabBranchesFor(role);
  final reachable = switch (role) {
    // Invitations is an account-sheet entry rather than a fifth tab: four
    // tabs beside the account slot is the ceiling before labels truncate at
    // 320px, and Club Players is the destination a club opens daily. It
    // still gets a Dashboard quick action, which is where a club that has
    // just added players actually goes looking for it.
    // Notifications is deliberately absent from every list below. It was
    // here while the account sheet was the only route to it; the header
    // bell is now that route, on every screen, and listing it here as well
    // would put the same destination behind two controls one tap apart —
    // with the bell carrying the unread count and the menu row silently
    // not. `/notifications` stays a real route, reached from the bell's
    // panel.
    UserRole.club => const [
      AppBranch.clubGroups,
      AppBranch.search,
      AppBranch.clubTournaments,
      AppBranch.clubSubscriptions,
      AppBranch.clubPayments,
      AppBranch.clubTreasury,
      AppBranch.clubCoaches,
      AppBranch.clubInvitations,
      AppBranch.savedPlayers,
      AppBranch.community,
      AppBranch.store,
      AppBranch.settings,
    ],
    // Same call as the Club's: Invitations is an account-sheet entry, not a
    // fourth tab displacing Community.
    UserRole.player => const [
      AppBranch.playerInvitations,
      AppBranch.playerTournaments,
      AppBranch.playerAttendance,
      AppBranch.playerSubscription,
      AppBranch.calendar,
      AppBranch.store,
      AppBranch.settings,
    ],
    UserRole.coach => const [
      AppBranch.clubGroups,
      AppBranch.clubPayments,
      AppBranch.clubPlayers,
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
    _ => const [AppBranch.settings],
  };
  return [
    for (final branch in reachable)
      if (!tabs.contains(branch)) branch,
  ];
}
