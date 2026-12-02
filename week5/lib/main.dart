import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';

import 'core/network/movie_log_client.dart';
import 'core/network/tmdb_client.dart';
import 'core/storage/token_storage.dart';
import 'data/services/auth_api_service.dart';
import 'data/services/favorite_api_service.dart';
import 'data/services/member_api_service.dart';
import 'data/services/rating_api_service.dart';
import 'data/services/sign_up_service.dart';
import 'data/services/tmdb_movie_service.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';
import 'view_models/auth_view_model.dart';
import 'view_models/learning_member_session.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  final tmdbClient = createTmdbClient();
  final publicClient = createMovieLogClient();
  final tokenStorage = SecureTokenStorage(const FlutterSecureStorage());
  final authClient = createAuthMovieLogClient(tokenStorage);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthViewModel(
            AuthApiService(publicClient),
            MemberApiService(authClient),
            tokenStorage,
          )..restoreSession(),
        ),
        Provider(create: (_) => TmdbMovieService(tmdbClient)),
        Provider(create: (_) => SignUpService(publicClient)),
        Provider(create: (_) => RatingApiService(publicClient)),
        Provider(create: (_) => FavoriteApiService(authClient)),
        ChangeNotifierProvider(create: (_) => LearningMemberSession()),
      ],
      child: const MovieLogApp(),
    ),
  );
}

class MovieLogApp extends StatefulWidget {
  const MovieLogApp({super.key});

  @override
  State<MovieLogApp> createState() => _MovieLogAppState();
}

class _MovieLogAppState extends State<MovieLogApp> {
  late final _router = AppRouter.createRouter(context.read<AuthViewModel>());

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'MovieLog',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: _router,
    );
  }
}