import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/app_theme.dart';

class TfdHomePage extends StatefulWidget {
  const TfdHomePage({Key? key}) : super(key: key);

  @override
  State<TfdHomePage> createState() => _TfdHomePageState();
}

class _TfdHomePageState extends State<TfdHomePage> {
  String mensagem = 'Carregando...';
  bool loading = true;

  @override
  void initState() {
    super.initState();
    carregarTfd();
  }

  Future<void> carregarTfd() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null || token.isEmpty) {
        setState(() {
          mensagem = 'Token não encontrado';
          loading = false;
        });
        return;
      }

      final dio = Dio();
      dio.options.headers['Authorization'] = 'Bearer $token';

      final response = await dio.get(
        'http://192.168.0.12:3000/modulos/tfd',
      );

      setState(() {
        mensagem = response.data['message'] ?? 'TFD carregado';
        loading = false;
      });
    } catch (e) {
      print('Erro TFD: $e');
      setState(() {
        mensagem = 'Erro ao carregar TFD';
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TFD'),
      ),
      body: Center(
        child: loading
            ? const CircularProgressIndicator()
            : Card(
                margin: const EdgeInsets.all(20),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.local_hospital,
                        size: 64,
                        color: AppTheme.primary,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Módulo TFD',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        mensagem,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}