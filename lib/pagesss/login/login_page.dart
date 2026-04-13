import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/app_theme.dart';
import '../../models/modulo_model.dart';
import '../../modules/modulos/pages/modulos_page.dart';

class LoginPage extends StatefulWidget {
  final String base;

  const LoginPage({Key? key, required this.base}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController loginController = TextEditingController();
  final TextEditingController senhaController = TextEditingController();

  bool loading = false;
  bool obscurePassword = true;

  Future<void> fazerLogin() async {
    final login = loginController.text.trim();
    final senha = senhaController.text.trim();

    if (login.isEmpty || senha.isEmpty) {
      mostrarErro('Preencha usuário e senha');
      return;
    }

    setState(() => loading = true);

    try {
      final dio = Dio();

      final response = await dio.post(
        'http://192.168.0.12:3000/login',
        data: {
          'login': login,
          'password': senha,
          'base': widget.base,
        },
      );

      final data = response.data;
      print('Resposta da API: $data');

      if (data['success'] == true) {
        final prefs = await SharedPreferences.getInstance();

        await prefs.setString('token', data['token'] ?? '');
        await prefs.setString('base', data['base'] ?? '');
        await prefs.setString('username', data['user']['username'] ?? '');
        await prefs.setString('email', data['user']['email'] ?? '');

        final List<dynamic> lista = data['modulos'] ?? [];
        final modulos = lista
            .map((item) => ModuloModel.fromJson(item))
            .toList();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['message'] ?? 'Login realizado com sucesso'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ModulosPage(modulos: modulos),
          ),
        );
      } else {
        mostrarErro(data['message'] ?? 'Erro no login');
      }
    } on DioException catch (e) {
      print('ERRO DIO: ${e.response?.data}');
      mostrarErro(
        e.response?.data?['message']?.toString() ??
            'Erro ao conectar com o servidor',
      );
    } catch (e) {
      print('ERRO GERAL: $e');
      mostrarErro('Erro inesperado');
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  void mostrarErro(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  void dispose() {
    loginController.dispose();
    senhaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final municipio = widget.base.toUpperCase();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.primary, AppTheme.secondary],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/images/logo.png',
                      height: 90,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.lock,
                        size: 70,
                        color: AppTheme.primary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Acesso ao Sistema',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Município: $municipio',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: loginController,
                      decoration: const InputDecoration(
                        labelText: 'Usuário ou Email',
                        prefixIcon: Icon(Icons.person),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: senhaController,
                      obscureText: obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Senha',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscurePassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              obscurePassword = !obscurePassword;
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    ElevatedButton(
                      onPressed: loading ? null : fazerLogin,
                      child: loading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Entrar'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}