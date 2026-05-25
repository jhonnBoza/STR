import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
import 'config/theme.dart';
import 'providers/app_providers.dart';
import 'router/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await initializeDateFormatting('es_PE', null);

  if (SupabaseConfig.isConfigured && !SupabaseConfig.demoMode) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.anonKey,
    );
  }

  runApp(const ControlTsrApp());
}

class ControlTsrApp extends StatefulWidget {
  const ControlTsrApp({super.key});

  @override
  State<ControlTsrApp> createState() => _ControlTsrAppState();
}

class _ControlTsrAppState extends State<ControlTsrApp> {
  late final AuthProvider _authProvider;

  @override
  void initState() {
    super.initState();
    _authProvider = AuthProvider();
    _authProvider.init();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _authProvider),
        ChangeNotifierProvider(create: (_) => ViajeProvider()),
        ChangeNotifierProvider(create: (_) => UnidadProvider()),
      ],
      child: Builder(
        builder: (context) {
          final auth = context.watch<AuthProvider>();
          if (auth.inicializando) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              home: Scaffold(
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.local_shipping, size: 64, color: AppTheme.primaryBlue),
                      SizedBox(height: 16),
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text(AppConstants.appNombre),
                    ],
                  ),
                ),
              ),
            );
          }

          final router = AppRouter.createRouter(auth);
          return MaterialApp.router(
            title: AppConstants.appNombre,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            locale: const Locale('es', 'PE'),
            routerConfig: router,
          );
        },
      ),
    );
  }
}
