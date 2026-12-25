import 'package:flutter/foundation.dart' show ValueKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/presentation/admin_overview_page.dart';
import '../../features/admin/presentation/admin_players_clubs_page.dart';
import '../../features/admin/presentation/admin_site_settings_page.dart';
import '../../features/admin/presentation/admin_store_page.dart';
import '../../features/admin/presentation/admin_users_page.dart';
import '../../features/auth/application/session_controller.dart';
import '../../features/auth/application/session_state.dart';
import '../../features/auth/domain/entities/user_role.dart';
import '../../features/auth/presentation/forgot_password_page.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/auth/presentation/register_page.dart';
import '../../features/auth/presentation/reset_password_page.dart';
import '../../features/club/presentation/edit_club_profile_page.dart';
import '../../features/club/presentation/my_club_profile_page.dart';
import '../../features/club/presentation/public_club_profile_page.dart';
import '../../features/club/presentation/public_clubs_listing_page.dart';
import '../../features/club_players/presentation/add_club_player_page.dart';
import '../../features/club_players/presentation/club_players_page.dart';
import '../../features/club_players/presentation/edit_club_player_page.dart';
import '../../features/calendar_events/presentation/calendar_page.dart';
import '../../features/calendar_events/presentation/event_detail_page.dart';
import '../../features/coach/presentation/club_coaches_page.dart';
import '../../features/coach/presentation/club_context_gate.dart';
import '../../features/coach/presentation/coach_clubs_page.dart';
import '../../features/coach/presentation/edit_coach_profile_page.dart';
import '../../features/coach/presentation/my_coach_profile_page.dart';
import '../../features/coach/presentation/public_coach_profile_page.dart';
import '../../features/community/presentation/community_page.dart';
import '../../features/dashboard/presentation/dashboard_page.dart';
import '../../features/invitations/presentation/club_invitations_page.dart';
import '../../features/invitations/presentation/player_invitations_page.dart';
import '../../features/notifications/presentation/notifications_page.dart';
import '../../features/subscriptions/presentation/payments_pages.dart';
import '../../features/subscriptions/presentation/subscriptions_pages.dart';
import '../../features/treasury/presentation/treasury_pages.dart';
import '../../features/training_groups/presentation/attendance_pages.dart';
import '../../features/training_groups/presentation/training_group_form_page.dart';
import '../../features/training_groups/presentation/training_groups_pages.dart';
import '../../features/tournaments/presentation/club_tournaments_pages.dart';
import '../../features/tournaments/presentation/player_tournaments_pages.dart';
import '../../features/tournaments/presentation/tournament_form_page.dart';
import '../../features/player/presentation/edit_profile_page.dart';
import '../../features/player/presentation/my_profile_preview_page.dart';
import '../../features/player/presentation/my_skills_page.dart';
import '../../features/player/presentation/my_traits_page.dart';
import '../../features/player/presentation/public_player_profile_page.dart';
import '../../features/saved_players/presentation/saved_players_page.dart';
import '../../features/search/presentation/public_players_listing_page.dart';
import '../../features/search/presentation/search_players_page.dart';
import '../../features/settings/presentation/mobile/settings_page_mobile.dart';
import '../../features/settings/presentation/settings_page.dart';
import '../../features/splash/presentation/splash_page.dart';
import '../navigation/app_branches.dart';
import '../navigation/external_store.dart';
import '../widgets/app_shell.dart';
import '../widgets/mobile/component_gallery_page.dart';
import 'app_page_transitions.dart';
import 'go_router_refresh_notifier.dart';

// Guest-only auth pages — an authenticated user is bounced away from these.
const _publicRoutes = {
  '/login',
  '/register',
  '/forgot-password',
  '/reset-password',
};

// Public listings — reachable with or without a session, and never bounce
// an authenticated user away either. The marketing pages that used to sit
// here (/home, /about, /pricing, /contact) moved to the website on
// sportxhup.com; the app opens on sign-in instead.
const _marketingRoutes = {'/players', '/clubs'};

/// Public player profiles and public club profiles are shareable URLs:
/// reachable with or without a session, so unlike [_publicRoutes] they
/// never trigger the "authenticated users get bounced to /dashboard"
/// redirect.
bool _isPublicPlayerProfile(String path) => path.startsWith('/players/');
bool _isPublicClubProfile(String path) => path.startsWith('/clubs/');
bool _isPublicCoachProfile(String path) => path.startsWith('/coaches/');

/// The storefront moved to the website. `/store` and anything below it (an
/// old shared product link on the web build) is public and lands on the one
/// page that links out to sportxhup.com/store.
bool _isStoreRoute(String path) =>
    path == '/store' || path.startsWith('/store/');

/// The in-shell path for a public profile URL, or `null` if [path] is not
/// one. `/players/abc` becomes `/search/players/abc`.
///
/// Only the exact two-segment forms map: `/players` on its own is the
/// public listing, which is a marketing page and stays one.
String? _inShellProfilePath(String path) {
  for (final prefix in const ['/players/', '/clubs/', '/coaches/']) {
    if (!path.startsWith(prefix)) continue;
    final id = path.substring(prefix.length);
    if (id.isEmpty || id.contains('/')) return null;
    return '/search$path';
  }
  return null;
}

bool _isMarketingRoute(String path) =>
    _marketingRoutes.contains(path) ||
    _isPublicPlayerProfile(path) ||
    _isPublicClubProfile(path) ||
    _isPublicCoachProfile(path);

/// Compiled in only when built with `--dart-define=SXH_GALLERY=true`. Guards
/// the component gallery (see [ComponentGalleryPage]) — a preview surface for
/// components that otherwise only exist behind a login, and one that has no
/// business in a production bundle.
const _galleryEnabled = bool.fromEnvironment('SXH_GALLERY');
const _galleryRoute = '/dev/gallery';

bool _isAdminRoute(String path) => path.startsWith('/admin/');

// Club screens a coach may also use, on behalf of their active club (the
// server checks each action against that coach's permissions).
bool _isClubRoute(String path) =>
    path.startsWith('/club/players') ||
    path.startsWith('/club/invitations') ||
    path.startsWith('/club/groups') ||
    path.startsWith('/club/payments') ||
    path.startsWith('/club/tournaments');

// Managing a club's coaching staff is the club account's alone.
// So are its players' subscriptions — they are the club's money.
bool _isClubOnlyRoute(String path) =>
    path.startsWith('/club/coaches') ||
    path.startsWith('/club/subscriptions') ||
    path.startsWith('/club/treasury');

bool _isCoachRoute(String path) => path.startsWith('/coach/');

// Narrower than it looks: the Player profile and skills screens are not
// listed, because they have always been reachable by any role (they render
// the caller's own profile, and a Club simply has none). Invitations is
// different — its send action is PLAYER-only on the server, so a Club that
// wandered in would meet a 403 instead of a screen.
bool _isPlayerRoute(String path) =>
    path.startsWith('/player/invitations') ||
    path.startsWith('/player/attendance') ||
    path.startsWith('/player/subscription') ||
    path.startsWith('/player/tournaments');

// Where an authenticated session lands after splash/login, or gets bounced
// back to when it hits a route it doesn't own — a Player's home is their
// own profile, everyone else's is the dashboard.
String _landingRoute(SessionState session) =>
    session.user?.role == UserRole.player ? '/player/preview' : '/dashboard';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: GoRouterRefreshNotifier(ref, sessionControllerProvider),
    redirect: (context, state) {
      final session = ref.read(sessionControllerProvider);
      final path = state.matchedLocation;

      // A signed-in reader gets the in-shell copy of a public profile, so
      // opening one keeps the tab bar and the header instead of dropping
      // them. Checked before the marketing pass-through below, which would
      // otherwise let these through untouched.
      //
      // Only once the session is actually known: during restore() the
      // answer is not "no", it is "not yet", and guessing would flash the
      // public page at a member. refreshListenable re-runs this the moment
      // restore() lands, which moves them in without a second tap.
      if (session.status == SessionStatus.authenticated) {
        final inShell = _inShellProfilePath(path);
        if (inShell != null) return inShell;
        // The public listings are the guest view (sign-in bar, no shell).
        // A member gets the same search inside the app instead.
        if (_marketingRoutes.contains(path) &&
            session.user?.role != UserRole.admin) {
          return '/search';
        }
      }

      // The public marketing site and public profile/listing deep links are
      // session-independent — checked before the splash gate below, so a
      // cold load renders the page directly instead of being forced through
      // '/' and losing the requested path once restore() resolves.
      if (_isMarketingRoute(path)) return null;

      // Session-independent too: it only links out to the website's store.
      if (_isStoreRoute(path)) return path == '/store' ? null : '/store';

      // Session-independent for the same reason: it renders components, not
      // anyone's data.
      if (_galleryEnabled && path.startsWith('/dev/')) return null;

      // Force every cold load through splash first, so it can call
      // SessionController.restore() before any protected/public route
      // renders — a direct deep link during this window would otherwise
      // render with an unverified session.
      if (session.status == SessionStatus.unknown) {
        return path == '/' ? null : '/';
      }

      final isAuthenticated = session.status == SessionStatus.authenticated;

      // Root '/' is the technical splash/session-restore route, not a page
      // in its own right — once restore() resolves, send the visitor
      // straight to their dashboard or to sign-in. The marketing home page
      // lives on the website now, so the app opens on the login screen.
      if (path == '/') {
        return isAuthenticated ? _landingRoute(session) : '/login';
      }

      final isPublicRoute = _publicRoutes.contains(path);
      if (!isAuthenticated && !isPublicRoute) return '/login';
      if (isAuthenticated && isPublicRoute) return _landingRoute(session);

      // Admin tooling is only for ADMIN accounts — everyone else gets
      // bounced back to their own landing route, same as a Player hitting a
      // Club-only route would be if one existed.
      if (_isAdminRoute(path) && session.user?.role != UserRole.admin) {
        return _landingRoute(session);
      }

      // Adding/managing players directly is a Club-only tool, same
      // enforcement shape as the admin check above.
      final role = session.user?.role;
      if (_isClubRoute(path) &&
          role != UserRole.club &&
          role != UserRole.coach) {
        return _landingRoute(session);
      }
      if (_isClubOnlyRoute(path) && role != UserRole.club) {
        return _landingRoute(session);
      }
      if (_isCoachRoute(path) && role != UserRole.coach) {
        return _landingRoute(session);
      }
      if (_isPlayerRoute(path) && session.user?.role != UserRole.player) {
        return _landingRoute(session);
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashPage()),
      if (_galleryEnabled) ...[
        GoRoute(
          path: _galleryRoute,
          builder: (context, state) => const ComponentGalleryPage(),
        ),
        // The real Settings screen, previewed without the shell around it —
        // enough to see AppScaffoldMobile's collapsing blurred bar and the
        // grouped rows. The session is whatever the browser has, so the
        // account email is blank here rather than stubbed.
        GoRoute(
          path: '/dev/settings',
          builder: (context, state) => const SettingsPageMobile(),
        ),
      ],
      GoRoute(
        path: '/players',
        builder: (context, state) => const PublicPlayersListingPage(),
      ),
      GoRoute(
        path: '/clubs',
        builder: (context, state) => const PublicClubsListingPage(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) =>
            ResetPasswordPage(token: state.uri.queryParameters['token']),
      ),
      GoRoute(
        path: '/players/:id',
        builder: (context, state) =>
            PublicPlayerProfilePage(playerId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/clubs/:id',
        builder: (context, state) =>
            PublicClubProfilePage(clubId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/coaches/:id',
        builder: (context, state) =>
            PublicCoachProfilePage(coachId: state.pathParameters['id']!),
      ),
      // The authenticated app shares one persistent shell (sidebar/topbar on
      // desktop, bottom-nav/topbar on mobile) so navigating between screens
      // never loses the app chrome.
      //
      // It's a *stateful* shell: each branch below owns a Navigator and keeps
      // its own state and scroll position, so switching tabs returns you to
      // what you were looking at instead of rebuilding the screen. That's the
      // difference between "the app remembered where I was" and "the page
      // reloaded", and it is why the branch list is derived from
      // [AppBranch.values] — the shell reads `currentIndex` back out of it.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [for (final branch in AppBranch.values) _branchFor(branch)],
      ),
    ],
  );
});

/// The routes belonging to [branch]. Every authenticated route lives in
/// exactly one branch; a screen reached *from* another screen (an edit form,
/// an add form) belongs to the same branch as the screen that owns it, so
/// opening it keeps the tab you were on selected.
///
/// The routes within a branch are declared flat rather than nested, which
/// keeps every URL exactly as it was — `/player/edit` did not become
/// `/player/preview/edit`. The trade is that there is no navigator stack to
/// pop, so a detail screen declares where its back button goes via
/// [AppRouteMeta.parentPath] instead.
StatefulShellBranch _branchFor(AppBranch branch) {
  return StatefulShellBranch(
    routes: switch (branch) {
      AppBranch.home => [
        GoRoute(
          path: '/dashboard',
          pageBuilder: (context, state) =>
              fadePage(state: state, child: const DashboardPage()),
        ),
      ],
      AppBranch.playerProfile => [
        GoRoute(
          path: '/player/preview',
          pageBuilder: (context, state) =>
              fadePage(state: state, child: const MyProfilePreviewPage()),
        ),
        GoRoute(
          path: '/player/edit',
          pageBuilder: (context, state) =>
              slidePage(state: state, child: const EditProfilePage()),
        ),
      ],
      AppBranch.playerSkills => [
        GoRoute(
          path: '/player/skills',
          pageBuilder: (context, state) =>
              fadePage(state: state, child: const MySkillsPage()),
        ),
        GoRoute(
          path: '/player/traits',
          pageBuilder: (context, state) =>
              slidePage(state: state, child: const MyTraitsPage()),
        ),
      ],
      AppBranch.playerInvitations => [
        GoRoute(
          path: '/player/invitations',
          pageBuilder: (context, state) =>
              fadePage(state: state, child: const PlayerInvitationsPage()),
        ),
      ],
      AppBranch.clubProfile => [
        GoRoute(
          path: '/club/preview',
          pageBuilder: (context, state) => fadePage(
            state: state,
            child: const ClubContextGate(child: MyClubProfilePage()),
          ),
        ),
        GoRoute(
          path: '/club/edit',
          pageBuilder: (context, state) => slidePage(
            state: state,
            child: const ClubContextGate(child: EditClubProfilePage()),
          ),
        ),
      ],
      AppBranch.clubPlayers => [
        GoRoute(
          path: '/club/players',
          pageBuilder: (context, state) => fadePage(
            state: state,
            child: const ClubContextGate(child: ClubPlayersPage()),
          ),
        ),
        GoRoute(
          path: '/club/players/new',
          pageBuilder: (context, state) => slidePage(
            state: state,
            child: const ClubContextGate(child: AddClubPlayerPage()),
          ),
        ),
        GoRoute(
          path: '/club/players/:userId/edit',
          pageBuilder: (context, state) => slidePage(
            state: state,
            child: ClubContextGate(
              child: EditClubPlayerPage(
                userId: state.pathParameters['userId']!,
              ),
            ),
          ),
        ),
      ],
      AppBranch.clubInvitations => [
        GoRoute(
          path: '/club/invitations',
          pageBuilder: (context, state) => fadePage(
            state: state,
            child: const ClubContextGate(child: ClubInvitationsPage()),
          ),
        ),
      ],
      AppBranch.clubSubscriptions => [
        GoRoute(
          path: '/club/subscriptions',
          pageBuilder: (context, state) =>
              fadePage(state: state, child: const ClubSubscriptionsPage()),
        ),
        GoRoute(
          path: '/club/subscriptions/:playerUserId',
          pageBuilder: (context, state) => slidePage(
            state: state,
            child: ClubPlayerSubscriptionsPage(
              playerUserId: state.pathParameters['playerUserId']!,
            ),
          ),
        ),
      ],
      AppBranch.clubPayments => [
        GoRoute(
          path: '/club/payments',
          pageBuilder: (context, state) => fadePage(
            state: state,
            child: const ClubContextGate(child: ClubPaymentsPage()),
          ),
        ),
        GoRoute(
          path: '/club/payments/:playerUserId',
          pageBuilder: (context, state) => slidePage(
            state: state,
            child: ClubContextGate(
              child: PlayerPaymentsPage(
                playerUserId: state.pathParameters['playerUserId']!,
              ),
            ),
          ),
        ),
      ],
      AppBranch.clubTreasury => [
        GoRoute(
          path: '/club/treasury',
          pageBuilder: (context, state) {
            final month = state.uri.queryParameters['month'];
            return fadePage(
              state: state,
              child: ClubTreasuryPage(
                key: ValueKey(month),
                initialMonth: month,
              ),
            );
          },
        ),
        GoRoute(
          path: '/club/treasury/months',
          pageBuilder: (context, state) =>
              slidePage(state: state, child: const TreasuryMonthsPage()),
        ),
      ],
      AppBranch.clubTournaments => [
        GoRoute(
          path: '/club/tournaments',
          pageBuilder: (context, state) => fadePage(
            state: state,
            child: const ClubContextGate(child: ClubTournamentsPage()),
          ),
        ),
        GoRoute(
          path: '/club/tournaments/new',
          pageBuilder: (context, state) => slidePage(
            state: state,
            child: const ClubContextGate(child: TournamentFormPage()),
          ),
        ),
        GoRoute(
          path: '/club/tournaments/:id',
          pageBuilder: (context, state) => slidePage(
            state: state,
            child: ClubContextGate(
              child: ClubTournamentDetailPage(
                tournamentId: state.pathParameters['id']!,
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/club/tournaments/:id/edit',
          pageBuilder: (context, state) => slidePage(
            state: state,
            child: ClubContextGate(
              child: TournamentFormPage(
                tournamentId: state.pathParameters['id']!,
              ),
            ),
          ),
        ),
      ],
      AppBranch.clubGroups => [
        GoRoute(
          path: '/club/groups',
          pageBuilder: (context, state) => fadePage(
            state: state,
            child: const ClubContextGate(child: TrainingGroupsPage()),
          ),
        ),
        GoRoute(
          path: '/club/groups/new',
          pageBuilder: (context, state) => slidePage(
            state: state,
            child: const ClubContextGate(child: TrainingGroupFormPage()),
          ),
        ),
        GoRoute(
          path: '/club/groups/:id',
          pageBuilder: (context, state) => slidePage(
            state: state,
            child: ClubContextGate(
              child: TrainingGroupPage(groupId: state.pathParameters['id']!),
            ),
          ),
        ),
        GoRoute(
          path: '/club/groups/:id/edit',
          pageBuilder: (context, state) => slidePage(
            state: state,
            child: ClubContextGate(
              child: TrainingGroupFormPage(
                groupId: state.pathParameters['id']!,
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/club/groups/:id/sessions/:eventId',
          pageBuilder: (context, state) => slidePage(
            state: state,
            child: ClubContextGate(
              child: AttendancePage(eventId: state.pathParameters['eventId']!),
            ),
          ),
        ),
      ],
      AppBranch.playerAttendance => [
        GoRoute(
          path: '/player/attendance',
          pageBuilder: (context, state) =>
              fadePage(state: state, child: const MyAttendancePage()),
        ),
      ],
      AppBranch.playerTournaments => [
        GoRoute(
          path: '/player/tournaments',
          pageBuilder: (context, state) =>
              fadePage(state: state, child: const MyTournamentsPage()),
        ),
        GoRoute(
          path: '/player/tournaments/:id',
          pageBuilder: (context, state) => slidePage(
            state: state,
            child: MyTournamentDetailPage(
              tournamentId: state.pathParameters['id']!,
            ),
          ),
        ),
      ],
      AppBranch.playerSubscription => [
        GoRoute(
          path: '/player/subscription',
          pageBuilder: (context, state) =>
              fadePage(state: state, child: const MySubscriptionPage()),
        ),
      ],
      AppBranch.clubCoaches => [
        GoRoute(
          path: '/club/coaches',
          pageBuilder: (context, state) =>
              fadePage(state: state, child: const ClubCoachesPage()),
        ),
      ],
      AppBranch.coachProfile => [
        GoRoute(
          path: '/coach/preview',
          pageBuilder: (context, state) =>
              fadePage(state: state, child: const MyCoachProfilePage()),
        ),
        GoRoute(
          path: '/coach/edit',
          pageBuilder: (context, state) =>
              slidePage(state: state, child: const EditCoachProfilePage()),
        ),
      ],
      AppBranch.coachClubs => [
        GoRoute(
          path: '/coach/clubs',
          pageBuilder: (context, state) =>
              fadePage(state: state, child: const CoachClubsPage()),
        ),
      ],
      AppBranch.search => [
        GoRoute(
          path: '/search',
          pageBuilder: (context, state) =>
              fadePage(state: state, child: const SearchPlayersPage()),
        ),
        // The signed-in twins of the two public profile routes.
        //
        // `/players/:id` and `/clubs/:id` are declared outside this shell so
        // a visitor with no account can open a shared link. That is right
        // for them and wrong for everyone else: a member who tapped a search
        // result was taken out of the shell entirely, losing the tab bar,
        // the header, and the saved scroll position of every tab. The
        // redirect in [appRouterProvider] sends a signed-in reader here
        // instead, and the public URLs stay exactly as shareable as before.
        //
        // Search owns them because search is where nearly every profile is
        // opened from, by both roles. A profile reached from Invitations
        // will leave Search highlighted, which is a smaller wrong than
        // dropping the whole shell was.
        GoRoute(
          path: '/search/players/:id',
          pageBuilder: (context, state) => fadePage(
            state: state,
            child: PublicPlayerProfilePage(
              playerId: state.pathParameters['id']!,
            ),
          ),
        ),
        GoRoute(
          path: '/search/coaches/:id',
          pageBuilder: (context, state) => fadePage(
            state: state,
            child: PublicCoachProfilePage(coachId: state.pathParameters['id']!),
          ),
        ),
        GoRoute(
          path: '/search/clubs/:id',
          pageBuilder: (context, state) => fadePage(
            state: state,
            child: PublicClubProfilePage(clubId: state.pathParameters['id']!),
          ),
        ),
      ],
      AppBranch.savedPlayers => [
        GoRoute(
          path: '/saved-players',
          pageBuilder: (context, state) =>
              fadePage(state: state, child: const SavedPlayersPage()),
        ),
      ],
      AppBranch.community => [
        GoRoute(
          path: '/community',
          pageBuilder: (context, state) =>
              fadePage(state: state, child: const CommunityPage()),
        ),
      ],
      // The store lives on the website now. The tab opens it in the browser
      // (see _selectBranch in app_shell.dart); this page only catches a
      // direct visit to '/store'.
      AppBranch.store => [
        GoRoute(
          path: '/store',
          pageBuilder: (context, state) =>
              fadePage(state: state, child: const ExternalStorePage()),
        ),
      ],
      AppBranch.calendar => [
        GoRoute(
          path: '/calendar',
          pageBuilder: (context, state) => fadePage(
            state: state,
            child: const ClubContextGate(child: CalendarPage()),
          ),
        ),
        GoRoute(
          path: '/calendar/:id',
          pageBuilder: (context, state) => slidePage(
            state: state,
            child: ClubContextGate(
              child: EventDetailPage(eventId: state.pathParameters['id']!),
            ),
          ),
        ),
      ],
      AppBranch.adminOverview => [
        GoRoute(
          path: '/admin/overview',
          pageBuilder: (context, state) =>
              fadePage(state: state, child: const AdminOverviewPage()),
        ),
      ],
      AppBranch.adminUsers => [
        GoRoute(
          path: '/admin/users',
          pageBuilder: (context, state) =>
              fadePage(state: state, child: const AdminUsersPage()),
        ),
      ],
      AppBranch.adminPlayersClubs => [
        GoRoute(
          path: '/admin/players-clubs',
          pageBuilder: (context, state) =>
              fadePage(state: state, child: const AdminPlayersClubsPage()),
        ),
      ],
      AppBranch.adminStore => [
        GoRoute(
          path: '/admin/store',
          pageBuilder: (context, state) =>
              fadePage(state: state, child: const AdminStorePage()),
        ),
      ],
      AppBranch.adminSiteSettings => [
        GoRoute(
          path: '/admin/site-settings',
          pageBuilder: (context, state) =>
              fadePage(state: state, child: const AdminSiteSettingsPage()),
        ),
      ],
      AppBranch.notifications => [
        GoRoute(
          path: '/notifications',
          pageBuilder: (context, state) =>
              fadePage(state: state, child: const NotificationsPage()),
        ),
      ],
      AppBranch.settings => [
        GoRoute(
          path: '/settings',
          pageBuilder: (context, state) =>
              fadePage(state: state, child: const SettingsPage()),
        ),
      ],
    },
  );
}
