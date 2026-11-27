import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/theme/app_theme.dart';
import 'core/providers/locale_provider.dart';
import 'core/services/navigation_service.dart';
import 'core/routes/app_routes.dart';
import 'features/auth/presentation/screens/splash_screen.dart';
import 'features/saved/presentation/providers/wishlist_provider.dart';
import 'l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class _AppMaterialLocalizationsDelegate extends LocalizationsDelegate<MaterialLocalizations> {
  const _AppMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) {
    if (GlobalMaterialLocalizations.delegate.isSupported(locale)) {
      return GlobalMaterialLocalizations.delegate.load(locale);
    }
    return GlobalMaterialLocalizations.delegate.load(const Locale('en'));
  }

  @override
  bool shouldReload(_AppMaterialLocalizationsDelegate old) => false;
}

class _AppCupertinoLocalizationsDelegate extends LocalizationsDelegate<CupertinoLocalizations> {
  const _AppCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) {
    if (GlobalCupertinoLocalizations.delegate.isSupported(locale)) {
      return GlobalCupertinoLocalizations.delegate.load(locale);
    }
    return GlobalCupertinoLocalizations.delegate.load(const Locale('en'));
  }

  @override
  bool shouldReload(_AppCupertinoLocalizationsDelegate old) => false;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // High-performance image cache: keep up to 3000 images & 350MB decoded in RAM for 0ms reload
  PaintingBinding.instance.imageCache.maximumSize = 3000;
  PaintingBinding.instance.imageCache.maximumSizeBytes = 350 << 20;

  GoogleFonts.config.allowRuntimeFetching = true;

  try {
    await dotenv.load(fileName: '.env');
  } catch (e) {
    if (kDebugMode) {
      debugPrint('Error loading .env file: $e');
    }
  }

  runZonedGuarded(() {
    FlutterError.onError = (FlutterErrorDetails details) {
      final exception = details.exception;

      final isNetworkImage404 =
          exception is NetworkImageLoadException && exception.statusCode == 404;

      if (isNetworkImage404) {
        return;
      }

      FlutterError.presentError(details);
      if (kDebugMode) {
        debugPrint('Flutter Error: $exception');
        debugPrint('Stack Trace: ${details.stack}');
      }
    };

    runApp(const ProviderScope(child: GreenAfricaApp()));
  }, (error, stackTrace) {
    if (kDebugMode) {
      debugPrint('Uncaught (zone) error: $error');
      debugPrint('Stack Trace: $stackTrace');
    }
  });
}

class GreenAfricaApp extends ConsumerWidget {
  const GreenAfricaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    try {
      final locale = ref.watch(localeProvider);
      // Initialize wishlist provider on app startup
      ref.watch(savedProductsProvider);

      return MaterialApp(
        title: 'Green Africa Farm',
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          _AppMaterialLocalizationsDelegate(),
          _AppCupertinoLocalizationsDelegate(),
          GlobalWidgetsLocalizations.delegate,
        ],
        localeResolutionCallback: (deviceLocale, supportedLocales) {
          for (final supported in supportedLocales) {
            if (supported.languageCode == deviceLocale?.languageCode) {
              return supported;
            }
          }
          return const Locale('am');
        },
        theme: AppTheme.lightTheme,
        navigatorKey: NavigationService().navigatorKey,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: const SplashScreen(),
        builder: (context, child) {
          return ErrorBoundary(child: child ?? const SplashScreen());
        },
      );
    } catch (e) {
      print('Error building app: $e');
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 80, color: Colors.red),
                const SizedBox(height: 16),
                Text('Error: $e'),
              ],
            ),
          ),
        ),
      );
    }
  }
}

class ErrorBoundary extends StatefulWidget {
  final Widget child;

  const ErrorBoundary({super.key, required this.child});

  @override
  State<ErrorBoundary> createState() => _ErrorBoundaryState();
}

class _ErrorBoundaryState extends State<ErrorBoundary> {
  bool _hasError = false;
  String _errorMessage = '';
  FlutterExceptionHandler? _previousOnError;
  late final FlutterExceptionHandler _handler;
  bool _scheduled = false;

  @override
  void initState() {
    super.initState();
    _previousOnError = FlutterError.onError;
    _handler = (FlutterErrorDetails details) {
      if (!mounted) return;
      if (_hasError) {
        _previousOnError?.call(details);
        return;
      }
      final msg = details.exception.toString();
      if (msg.contains('Warning:') ||
          details.silent ||
          details.exception is NetworkImageLoadException) {
        _previousOnError?.call(details);
        return;
      }
      if (!_scheduled) {
        _scheduled = true;
        SchedulerBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          setState(() {
            _hasError = true;
            _errorMessage = details.exception.toString();
          });
        });
      }
      _previousOnError?.call(details);
    };
    FlutterError.onError = _handler;
  }

  @override
  void dispose() {
    if (FlutterError.onError == _handler) {
      FlutterError.onError = _previousOnError;
    }
    super.dispose();
  }

  @override
  void reassemble() {
    super.reassemble();
    if (kDebugMode) {
      _hasError = false;
      _errorMessage = '';
      _scheduled = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      final l10n = AppLocalizations.of(context);
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 80, color: Colors.red),
              const SizedBox(height: 16),
              Text(l10n?.somethingWentWrong ?? 'Something went wrong'),
              const SizedBox(height: 8),
              Text(_errorMessage, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _hasError = false;
                    _errorMessage = '';
                    _scheduled = false;
                  });
                },
                child: Text(l10n?.retry ?? 'Retry'),
              ),
            ],
          ),
        ),
      );
    }
    return widget.child;
  }
}
