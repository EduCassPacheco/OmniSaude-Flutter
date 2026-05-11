import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../core/app_theme.dart';
import '../../../shared/services/api_service.dart';

class RegisterPage extends StatefulWidget {
  final String base;

  const RegisterPage({Key? key, required this.base}) : super(key: key);

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final senhaController = TextEditingController();
  final confirmarSenhaController = TextEditingController();
  final nomeController = TextEditingController();
  final cpfController = TextEditingController();

  bool loading = false;
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  Future<void> registrarUsuario() async {

  final nome = nomeController.text.trim();
  final cpf = cpfController.text.trim();
  final username = usernameController.text.trim();
  final email = emailController.text.trim();
  final senha = senhaController.text.trim();
  final confirmarSenha = confirmarSenhaController.text.trim();

  if (nome.isEmpty ||
      cpf.isEmpty ||
      username.isEmpty ||
      email.isEmpty ||
      senha.isEmpty ||
      confirmarSenha.isEmpty) {
    mostrarErro('Preencha todos os campos');
    return;
  }


    if (!email.contains('@')) {
      mostrarErro('Informe um e-mail válido');
      return;
    }

    if (senha.length < 6) {
      mostrarErro('A senha precisa ter no mínimo 6 caracteres');
      return;
    }

    if (senha != confirmarSenha) {
      mostrarErro('As senhas não conferem');
      return;
    }

    setState(() => loading = true);

   try {
    final dio = ApiService.instance.client;

    final response = await dio.post(
      '/auth/register',
      data: {
        'nome': nome,
        'cpf': cpf,
        'username': username,
        'email': email,
        'password': senha,
        'base': widget.base,
      },
    );


      if (response.data is! Map<String, dynamic>) {
        mostrarErro('Resposta inválida do servidor');
        return;
      }

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              data['message']?.toString() ??
                  'Usuário cadastrado. Aguarde liberação do administrador.',
            ),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context);
      } else {
        mostrarErro(data['message']?.toString() ?? 'Erro ao cadastrar usuário');
      }
    } on DioException catch (e) {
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
      mostrarErro('Erro inesperado');
    } finally {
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
    usernameController.dispose();
    emailController.dispose();
    senhaController.dispose();
    confirmarSenhaController.dispose();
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
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/images/logo.png',
                        height: 90,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.person_add_alt_1,
                          size: 70,
                          color: AppTheme.primary,
                        ),
                      ),

                      const SizedBox(height: 18),

                      const Text(
                        'Criar Usuário',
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
                        controller: nomeController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Nome completo',
                          hintText: 'Digite seu nome completo',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),

                      const SizedBox(height: 16),

                      TextField(
                        controller: cpfController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'CPF',
                          hintText: '000.000.000-00',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: usernameController,
                        decoration: const InputDecoration(
                          labelText: 'Usuário',
                          prefixIcon: Icon(Icons.person),
                        ),
                      ),

                      const SizedBox(height: 16),

                      TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'E-mail',
                          prefixIcon: Icon(Icons.email_outlined),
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

                      const SizedBox(height: 16),

                      TextField(
                        controller: confirmarSenhaController,
                        obscureText: obscureConfirmPassword,
                        decoration: InputDecoration(
                          labelText: 'Confirmar senha',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              obscureConfirmPassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() {
                                obscureConfirmPassword =
                                    !obscureConfirmPassword;
                              });
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 22),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: loading ? null : registrarUsuario,
                          child: loading
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Cadastrar'),
                        ),
                      ),

                      const SizedBox(height: 10),

                      TextButton(
                        onPressed: loading
                            ? null
                            : () {
                                Navigator.pop(context);
                              },
                        child: const Text('Voltar para login'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
