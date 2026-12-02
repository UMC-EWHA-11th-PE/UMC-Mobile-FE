import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/models/tmdb_movie_dto.dart';
import '../data/services/favorite_api_service.dart';
import '../data/services/rating_api_service.dart';
import '../data/services/sign_up_service.dart';
import '../data/services/tmdb_movie_service.dart';
import '../screen/about_screen.dart';
import '../screen/favorites_screen.dart';
import '../screen/login_screen.dart';
import '../screen/main_screen.dart';
import '../screen/movie_detail_screen.dart';
import '../screen/movie_list_screen.dart';
import '../screen/my_ratings_screen.dart';
import '../screen/profile_screen.dart';
import '../screen/signup_screen.dart';
import '../view_models/auth_view_model.dart';
import '../view_models/favorites_view_model.dart';
import '../view_models/learning_member_session.dart';
import '../view_models/movie_detail_view_model.dart';
import '../view_models/my_ratings_view_model.dart';
import '../view_models/sign_up_view_model.dart';

class AppRouter {
  AppRouter._();

  static final rootNavigatorKey = GlobalKey<NavigatorState>();

  static GoRouter createRouter(AuthViewModel auth) {
    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: '/start',
      overridePlatformDefaultLocation: true,
      refreshListenable: auth,
      redirect: (context, state) => _redirect(auth.status, state.uri.path),
      routes: [
        GoRoute(
          path: '/start',
          builder: (context, state) => const _SessionSplashScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/signup',
          builder: (context, state) => ChangeNotifierProvider(
            create: (_) => SignUpViewModel(context.read<SignUpService>()),
            child: const SignUpScreen(),
          ),
        ),
        ShellRoute(
          builder: (context, state, child) => MainScreen(
            currentIndex: indexFromLocation(state.uri.path),
            child: child,
          ),
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) =>
                  const MovieListScreen(mode: MovieListMode.home),
            ),
            GoRoute(
              path: '/movies',
              builder: (context, state) =>
                  const MovieListScreen(mode: MovieListMode.browse),
              routes: [
                GoRoute(
                  path: 'search',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) =>
                      const MovieListScreen(mode: MovieListMode.search),
                ),
              ],
            ),
            GoRoute(
              path: '/my',
              builder: (context, state) => const ProfileScreen(),
              routes: [
                GoRoute(
                  path: 'favorites',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) =>
                      _withFavorites(context, auth, const FavoritesScreen()),
                ),
                GoRoute(
                  path: 'about',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) => const AboutScreen(),
                ),
                GoRoute(
                  path: 'ratings',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) {
                    final id = context
                        .read<LearningMemberSession>()
                        .memberIdFor(auth.member?.email);

                    if (id == null) {
                      return Scaffold(
                        appBar: AppBar(title: const Text('내가 등록한 평점')),
                        body: const Center(
                          child: Text('학습용 회원가입이 필요합니다.'),
                        ),
                      );
                    }

                    return ChangeNotifierProvider(
                      create: (_) => MyRatingsViewModel(
                        context.read<RatingApiService>(),
                        context.read<TmdbMovieService>(),
                        id,
                      )..load(),
                      child: const MyRatingsScreen(),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/movies/:movieId',
          builder: (context, state) {
            final movie = state.extra;

            if (movie is! TmdbMovieDto ||
                movie.id.toString() != state.pathParameters['movieId']) {
              return Scaffold(
                appBar: AppBar(title: const Text('영화 상세')),
                body: const Center(child: Text('영화 목록에서 다시 선택해 주세요.')),
              );
            }

            return ChangeNotifierProvider(
              create: (_) => MovieDetailViewModel(
                context.read<RatingApiService>(),
                context
                    .read<LearningMemberSession>()
                    .memberIdFor(auth.member?.email),
                movie.id,
              ),
              child: _withFavorites(
                context,
                auth,
                MovieDetailScreen(movie: movie),
              ),
            );
          },
        ),
      ],
    );
  }

  static Widget _withFavorites(
    BuildContext context,
    AuthViewModel auth,
    Widget child,
  ) {
    return ChangeNotifierProvider(
      key: ValueKey(auth.sessionVersion),
      create: (_) =>
          FavoritesViewModel(context.read<FavoriteApiService>(), auth)..load(),
      child: child,
    );
  }

  static String? _redirect(AuthStatus status, String path) {
    final isStart = path == '/start';
    final isPublic = path == '/login' || path == '/signup';

    return switch (status) {
      AuthStatus.initializing ||
      AuthStatus.retryRequired => isStart ? null : '/start',
      AuthStatus.signedOut ||
      AuthStatus.authenticating => isPublic ? null : '/login',
      AuthStatus.signedIn => isStart || isPublic ? '/home' : null,
    };
  }

  static int indexFromLocation(String path) {
    if (path.startsWith('/movies')) return 1;
    if (path.startsWith('/my')) return 2;
    return 0;
  }
}

class _SessionSplashScreen extends StatelessWidget {
  const _SessionSplashScreen();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset('assets/logos/movielog_logo.png', width: 96),
                const SizedBox(height: 16),
                Text(
                  'MovieLog',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 24),
                if (auth.status == AuthStatus.retryRequired) ...[
                  Text(
                    auth.message ?? '로그인 상태를 확인하지 못했어요.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: auth.restoreSession,
                    child: const Text('다시 시도'),
                  ),
                ] else ...[
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  const Text('로그인 상태를 확인하고 있어요.'),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}