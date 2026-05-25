import 'package:go_router/go_router.dart';

import '../providers/app_providers.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/otp_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/perfil/perfil_screen.dart';
import '../screens/viaje/detalle_viaje_screen.dart';
import '../screens/viaje/historial_screen.dart';
import '../screens/viaje/nuevo_viaje_screen.dart';
import '../screens/viaje/viaje_activo_screen.dart';
import '../widgets/design_widgets.dart';

class AppRouter {
  static GoRouter createRouter(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: '/',
      refreshListenable: authProvider,
      redirect: (context, state) {
        final autenticado = authProvider.autenticado;
        final ruta = state.matchedLocation;
        final rutasPublicas = {'/login', '/registro', '/otp'};

        if (authProvider.inicializando) return null;

        if (!autenticado && !rutasPublicas.contains(ruta)) return '/login';
        if (autenticado && rutasPublicas.contains(ruta)) return '/';
        return null;
      },
      routes: [
        GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
        GoRoute(path: '/registro', builder: (_, __) => const RegisterScreen()),
        GoRoute(
          path: '/otp',
          builder: (_, state) {
            final extra = state.extra as Map<String, dynamic>? ?? {};
            return OtpScreen(params: extra);
          },
        ),
        ShellRoute(
          builder: (context, state, child) => AppShell(child: child),
          routes: [
            GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
            GoRoute(path: '/nuevo-viaje', builder: (_, __) => const NuevoViajeScreen()),
            GoRoute(path: '/viaje-activo', builder: (_, __) => const ViajeActivoScreen()),
            GoRoute(path: '/historial', builder: (_, __) => const HistorialScreen()),
            GoRoute(
              path: '/viaje-detalle/:id',
              builder: (_, state) => DetalleViajeScreen(viajeId: state.pathParameters['id']!),
            ),
            GoRoute(path: '/perfil', builder: (_, __) => const PerfilScreen()),
          ],
        ),
      ],
    );
  }
}
