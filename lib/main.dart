import 'package:material_ui/material_ui.dart';

import 'controllers/autenticacao_controller.dart';
import 'models/usuario.dart';
import 'utils/constantes.dart';
import 'views/admin_home_view.dart';
import 'views/home_view.dart';
import 'views/login_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AutenticacaoController();
  Usuario? usuario;
  try {
    usuario = await controller.carregarSessao();
  } catch (_) {
    usuario = null;
  }
  runApp(FoundItApp(usuarioInicial: usuario));
}

class FoundItApp extends StatelessWidget {
  final Usuario? usuarioInicial;

  const FoundItApp({super.key, this.usuarioInicial});

  @override
  Widget build(BuildContext context) {
    final esquema = ColorScheme.fromSeed(
      seedColor: corPrincipal,
    ).copyWith(
      primary: corPrincipal,
      secondary: corDestaque,
    );

    return MaterialApp(
      title: nomeApp,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: esquema,
        scaffoldBackgroundColor: const Color(0xFFF4F6F7),
        appBarTheme: const AppBarTheme(
          backgroundColor: corPrincipal,
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFD7DEE2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: corPrincipal, width: 2),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: corPrincipal,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: usuarioInicial == null
          ? const LoginView()
          : usuarioInicial!.ehAdmin
              ? AdminHomeView(usuario: usuarioInicial!)
              : HomeView(usuario: usuarioInicial!),
    );
  }
}
