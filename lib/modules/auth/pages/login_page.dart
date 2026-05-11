import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/app_theme.dart';
import '../../../models/modulo_model.dart';
import '../../../shared/services/api_service.dart';
import '../../modulos/pages/modulos_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  final String base;

  const LoginPage({Key? key, required this.base}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Controllers dos campos de texto
  final TextEditingController loginController = TextEditingController();
  final TextEditingController senhaController = TextEditingController();

  // Controla estado do botão e loading
  bool loading = false;

  // Controla se a senha fica visível ou escondida
  bool obscurePassword = true;

  Future<void> fazerLogin() async {
    // Remove espaços antes/depois do texto digitado
    final login = loginController.text.trim();
    final senha = senhaController.text.trim();

    // Validação básica antes de chamar a API
    if (login.isEmpty || senha.isEmpty) {
      mostrarErro('Preencha usuário e senha');
      return;
    }

    setState(() => loading = true);

    try {
      final dio = ApiService.instance.client;

      // NOVA rota do backend reorganizado
      final response = await dio.post(
        '/auth/login',
        data: {'login': login, 'password': senha, 'base': widget.base},
      );

      // Debug útil para ver exatamente o que veio do backend
      print('Resposta bruta da API: ${response.data}');
      print('Tipo da resposta: ${response.data.runtimeType}');

      // Garante que a resposta seja um Map<String, dynamic>
      if (response.data is! Map<String, dynamic>) {
        mostrarErro('Resposta inválida do servidor');
        return;
      }

      final Map<String, dynamic> data = response.data;

      // Verifica se login foi aprovado
      if (data['success'] == true) {
        final prefs = await SharedPreferences.getInstance();

        // Salva token e dados básicos do usuário no celular
        await prefs.setString('token', data['token']?.toString() ?? '');
        await prefs.setString('base', data['base']?.toString() ?? '');
        await prefs.setString(
          'username',
          data['user']?['username']?.toString() ?? '',
        );
        await prefs.setString(
          'email',
          data['user']?['email']?.toString() ?? '',
        );

        // Converte a lista de módulos que veio da API
        final List<dynamic> lista = data['modulos'] ?? [];

        final modulos = lista
            .map((item) => ModuloModel.fromJson(item as Map<String, dynamic>))
            .toList();

        if (!mounted) return;

        // Mostra mensagem de sucesso
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              data['message']?.toString() ?? 'Login realizado com sucesso',
            ),
            backgroundColor: Colors.green,
          ),
        );

        // Vai para a tela de módulos
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => ModulosPage(modulos: modulos)),
        );
      } else {
        // Se a API respondeu sucesso = false
        mostrarErro(data['message']?.toString() ?? 'Erro no login');
      }
    } on DioException catch (e) {
      // Erros da chamada HTTP
      print('ERRO DIO: ${e.message}');
      print('ERRO DIO RESPONSE: ${e.response?.data}');

      final responseData = e.response?.data;

      if (responseData is Map<String, dynamic>) {
        mostrarErro(
          responseData['message']?.toString() ??
              'Erro ao conectar com o servidor',
        );
      } else {
        mostrarErro('Erro ao conectar com o servidor');
      }
    } catch (e) {
      // Outros erros inesperados
      print('ERRO GERAL: $e');
      mostrarErro('Erro inesperado');
    } finally {
      // Sempre desliga o loading no final
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  void mostrarErro(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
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
                    // Logo da empresa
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

                    // Campo login
                    TextField(
                      controller: loginController,
                      decoration: const InputDecoration(
                        labelText: 'Usuário ou Email',
                        prefixIcon: Icon(Icons.person),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Campo senha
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

                    // Botão entrar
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
                    const SizedBox(height: 10),

                    TextButton(
                      onPressed: loading
                          ? null
                          : () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      RegisterPage(base: widget.base),
                                ),
                              );
                            },
                      child: const Text('Criar novo usuário'),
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
