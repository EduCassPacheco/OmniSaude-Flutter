import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/app_theme.dart';
import '../../../models/modulo_model.dart';
import '../../municipio/pages/selecionar_municipio_page.dart';
import '../../tfd/pages/tfd_acess_page.dart';

class ModulosPage extends StatelessWidget {
  final List<ModuloModel> modulos;

  const ModulosPage({Key? key, required this.modulos}) : super(key: key);

  Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('base');
    await prefs.remove('username');
    await prefs.remove('email');

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const SelecionarMunicipioPage(),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Módulos'),
        actions: [
          IconButton(
            onPressed: () => logout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: modulos.isEmpty
          ? const Center(
              child: Text('Nenhum módulo disponível'),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: modulos.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 1.05,
              ),
              itemBuilder: (context, index) {
                final modulo = modulos[index];

                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    if (modulo.slug == 'tfd') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TfdAccessPage(),
                      ),
                    );
                    return;
                  }

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Módulo ${modulo.nome} ainda não implementado',
                        ),
                      ),
                    );
                  },
                  child: Card(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: const LinearGradient(
                          colors: [AppTheme.primary, AppTheme.secondary],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            modulo.nome,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}