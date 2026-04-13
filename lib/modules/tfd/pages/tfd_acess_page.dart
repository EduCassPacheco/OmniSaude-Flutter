import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../models/tfd_option_model.dart';
import '../services/tfd_service.dart';
import 'tfd_menu_page.dart';

/*
  Tela equivalente à "Módulo TFD - Acesso à unidade" do Yii.

  Aqui o usuário escolhe:
  - estabelecimento
  - local de trabalho
  - setor de trabalho
*/
class TfdAccessPage extends StatefulWidget {
  const TfdAccessPage({Key? key}) : super(key: key);

  @override
  State<TfdAccessPage> createState() => _TfdAccessPageState();
}

class _TfdAccessPageState extends State<TfdAccessPage> {
  late final TfdService service;

  bool loading = true;
  bool saving = false;

  List<TfdOptionModel> estabelecimentos = [];
  List<TfdOptionModel> locais = [];
  List<TfdOptionModel> setores = [];

  String? estabelecimentoSelecionado;
  String? localSelecionado;
  String? setorSelecionado;

  @override
  void initState() {
    super.initState();
    service = TfdService(Dio());
    carregarContextoInicial();
  }

  Future<void> carregarContextoInicial() async {
    try {
      setState(() => loading = true);

      final data = await service.getContext();

      setState(() {
        estabelecimentos = data['estabelecimentos'] ?? [];
        locais = data['locais'] ?? [];
        setores = data['setores'] ?? [];
      });

      /*
        Regra boa para mobile:
        se só existir 1 estabelecimento, seleciona automático.
      */
      if (estabelecimentos.length == 1) {
        estabelecimentoSelecionado =
            estabelecimentos.first.value.toString();
        await carregarLocaisAutomaticamente();
      }
    } catch (e) {
      mostrarErro('Erro ao carregar acesso do TFD');
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  Future<void> carregarLocaisAutomaticamente() async {
    if (estabelecimentoSelecionado == null) return;

    final lista = await service.getLocais(estabelecimentoSelecionado!);

    setState(() {
      locais = lista;
      localSelecionado = null;
      setores = [];
      setorSelecionado = null;
    });

    if (locais.length == 1) {
      localSelecionado = locais.first.value.toString();
      await carregarSetoresAutomaticamente();
    }
  }

  Future<void> carregarSetoresAutomaticamente() async {
    if (localSelecionado == null) return;

    final lista = await service.getSetores(localSelecionado!);

    setState(() {
      setores = lista;
      setorSelecionado = null;
    });

    if (setores.length == 1) {
      setorSelecionado = setores.first.value.toString();
    }
  }

  Future<void> entrarNoTfd() async {
    if (estabelecimentoSelecionado == null) {
      mostrarErro('Selecione um estabelecimento');
      return;
    }

    if (localSelecionado == null) {
      mostrarErro('Selecione um local de trabalho');
      return;
    }

    if (setorSelecionado == null) {
      mostrarErro('Selecione um setor de trabalho');
      return;
    }

    try {
      setState(() => saving = true);

      await service.saveContext(
        estabelecimentoCnes: estabelecimentoSelecionado!,
        localTrabalhoId: localSelecionado!,
        setorTrabalhoId: setorSelecionado!,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const TfdMenuPage(),
        ),
      );
    } catch (e) {
      mostrarErro('Erro ao salvar contexto do TFD');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  void mostrarErro(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TFD - Acesso à unidade'),
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 500),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Módulo TFD - Acesso à unidade',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),

                          DropdownButtonFormField<String>(
                            value: estabelecimentoSelecionado,
                            decoration: const InputDecoration(
                              labelText: 'Estabelecimento',
                              border: OutlineInputBorder(),
                            ),
                            items: estabelecimentos.map((item) {
                              return DropdownMenuItem<String>(
                                value: item.value.toString(),
                                child: Text(item.label),
                              );
                            }).toList(),
                            onChanged: (value) async {
                              setState(() {
                                estabelecimentoSelecionado = value;
                                localSelecionado = null;
                                setorSelecionado = null;
                                locais = [];
                                setores = [];
                              });

                              await carregarLocaisAutomaticamente();
                            },
                          ),

                          const SizedBox(height: 16),

                          DropdownButtonFormField<String>(
                            value: localSelecionado,
                            decoration: const InputDecoration(
                              labelText: 'Local de Trabalho',
                              border: OutlineInputBorder(),
                            ),
                            items: locais.map((item) {
                              return DropdownMenuItem<String>(
                                value: item.value.toString(),
                                child: Text(item.label),
                              );
                            }).toList(),
                            onChanged: (value) async {
                              setState(() {
                                localSelecionado = value;
                                setorSelecionado = null;
                                setores = [];
                              });

                              await carregarSetoresAutomaticamente();
                            },
                          ),

                          const SizedBox(height: 16),

                          DropdownButtonFormField<String>(
                            value: setorSelecionado,
                            decoration: const InputDecoration(
                              labelText: 'Setor de Trabalho',
                              border: OutlineInputBorder(),
                            ),
                            items: setores.map((item) {
                              return DropdownMenuItem<String>(
                                value: item.value.toString(),
                                child: Text(item.label),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                setorSelecionado = value;
                              });
                            },
                          ),

                          const SizedBox(height: 20),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: saving ? null : entrarNoTfd,
                              child: saving
                                  ? const CircularProgressIndicator(
                                      color: Colors.white,
                                    )
                                  : const Text('Entrar'),
                            ),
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