import 'package:flutter/material.dart';
import '../../../core/app_theme.dart';
import '../../auth/pages/login_page.dart';

class SelecionarMunicipioPage extends StatefulWidget {
  const SelecionarMunicipioPage({Key? key}) : super(key: key);

  @override
  State<SelecionarMunicipioPage> createState() =>
      _SelecionarMunicipioPageState();
}

class _SelecionarMunicipioPageState extends State<SelecionarMunicipioPage> {
  String? selecionado;

  final Map<String, String> municipios = {
    'BEZERROS': 'bezerros',
    'POMBOS': 'pombos',
    'DEMO': 'demo',
  };

  @override
  Widget build(BuildContext context) {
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
                        Icons.local_hospital,
                        size: 70,
                        color: AppTheme.primary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Selecionar Município',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Escolha o município para acessar o sistema',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    DropdownButtonFormField<String>(
                      value: selecionado,
                      decoration: const InputDecoration(
                        labelText: 'Município',
                      ),
                      items: municipios.keys.map((nome) {
                        return DropdownMenuItem<String>(
                          value: nome,
                          child: Text(nome),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selecionado = value;
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: selecionado == null
                          ? null
                          : () {
                              final base = municipios[selecionado]!;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => LoginPage(base: base),
                                ),
                              );
                            },
                      child: const Text('Continuar'),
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