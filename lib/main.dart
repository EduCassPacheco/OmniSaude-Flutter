import 'package:flutter/material.dart';
import 'core/app_theme.dart';
import 'modules/municipio/pages/selecionar_municipio_page.dart';

// void main() {
//   runApp(const MyApp());
// }
void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistema Saúde',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const SelecionarMunicipioPage(),
    );
  }
}