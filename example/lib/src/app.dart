import 'package:flutter_antplus/flutter_antplus.dart'
    show FlutterAntPlusLocalizations;
import 'package:flutter_antplus_demo/src/home_page.dart';
import 'package:flutter_heyteacher_logger/flutter_heyteacher_logger.dart';
import 'package:flutter_heyteacher_views/flutter_heyteacher_views.dart';
import 'package:go_router/go_router.dart' show GoRoute, GoRouter;
import 'package:material_ui/material_ui.dart';

/// The root application widget for Flutter ANT+ demo.
///
/// Sets up the theme configuration, registers localizations delegates,
/// and configures declarative routing using [GoRouter].
class App extends StatefulWidget {
  /// Creates the [App].
  const new({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      image: DecorationImage(
        fit: BoxFit.fill,
        image: AssetImage('assets/background.png'),
      ),
    ),
    child: MaterialApp.router(
      theme: ThemeViewModel.instance.lightTheme,
      darkTheme: ThemeViewModel.instance.darkTheme,
      localizationsDelegates: const [
        FlutterHeyteacherLoggerLocalizations.delegate,
        FlutterAntPlusLocalizations.delegate,
      ],
      routerConfig: GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const HomePage(),
            routes: [LoggingRouter.builder()],
          ),
        ],
      ),
    ),
  );
}
