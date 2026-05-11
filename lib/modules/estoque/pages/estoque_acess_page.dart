import 'package:flutter/material.dart';

import '../models/estoque_option_model.dart';
import '../services/estoque_service.dart';
import 'estoque_menu_page.dart';

class EstoqueAccessPage extends StatefulWidget {
  const EstoqueAccessPage({Key? key}) : super(key: key);

  @override
  State<EstoqueAccessPage> createState() => _EstoqueAccessPageState();
}

class _EstoqueAccessPageState extends State<EstoqueAccessPage> {
  late final EstoqueService service;

  bool loading = true;
  bool saving = false;

  List<EstoqueOptionModel> estabelecimentos = [];
  List<EstoqueOptionModel> locais = [];
  List<EstoqueOptionModel> setores = [];

  String? estabelecimentoSelecionado;
  String? localSelecionado;
  String? setorSelecionado;

  static const Color primary = Color(0xFF2F7E7B);
  static const Color secondary = Color(0xFF2B968E);
  static const Color background = Color(0xFFEAF2EF);

  @override
  void initState() {
    super.initState();
    service = EstoqueService();
    carregarContextoInicial();
  }

  Future<void> carregarContextoInicial() async {
    try {
      setState(() => loading = true);

      final data = await service.getContext();

      setState(() {
        estabelecimentos = data['estabelecimentos'] as List<EstoqueOptionModel>;
        locais = data['locais'] as List<EstoqueOptionModel>;
        setores = data['setores'] as List<EstoqueOptionModel>;
      });

      if (estabelecimentos.length == 1) {
        estabelecimentoSelecionado = estabelecimentos.first.value.toString();
        await carregarLocaisAutomaticamente();
      }
    } catch (e) {
      mostrarErro('Erro ao carregar acesso do estoque');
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

  Future<void> entrarNoEstoque() async {
    if (estabelecimentoSelecionado == null) {
      mostrarErro('Selecione um estabelecimento');
      return;
    }

    if (localSelecionado == null) {
      mostrarErro('Selecione um local de estoque');
      return;
    }

    if (setorSelecionado == null) {
      mostrarErro('Selecione um setor/departamento');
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
        MaterialPageRoute(builder: (_) => const EstoqueMenuPage()),
      );
    } catch (e) {
      mostrarErro('Erro ao salvar contexto do estoque');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  void mostrarErro(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  List<DropdownMenuItem<String>> montarItens(List<EstoqueOptionModel> lista) {
    return lista.map((item) {
      return DropdownMenuItem<String>(
        value: item.value.toString(),
        child: Text(item.label.toString()),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 550),
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 90,
                            height: 90,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              gradient: const LinearGradient(
                                colors: [primary, secondary],
                              ),
                            ),
                            child: const Icon(
                              Icons.inventory_2_rounded,
                              size: 46,
                              color: Colors.white,
                            ),
                          ),

                          const SizedBox(height: 20),

                          const Text(
                            'Módulo de Estoque',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2D2D),
                            ),
                            textAlign: TextAlign.center,
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            'Selecione a unidade e o local de estoque para continuar.',
                            style: TextStyle(
                              fontSize: 15,
                              color: Color(0xFF667776),
                              height: 1.5,
                            ),
                            textAlign: TextAlign.center,
                          ),

                          const SizedBox(height: 28),

                          DropdownButtonFormField<String>(
                            value: estabelecimentoSelecionado,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: 'Estabelecimento',
                              prefixIcon: const Icon(
                                Icons.local_hospital_outlined,
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            items: montarItens(estabelecimentos),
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

                          const SizedBox(height: 18),

                          DropdownButtonFormField<String>(
                            value: localSelecionado,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: 'Local de Estoque',
                              prefixIcon: const Icon(Icons.warehouse_outlined),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            items: montarItens(locais),
                            onChanged: (value) async {
                              setState(() {
                                localSelecionado = value;
                                setorSelecionado = null;
                                setores = [];
                              });

                              await carregarSetoresAutomaticamente();
                            },
                          ),

                          const SizedBox(height: 18),

                          DropdownButtonFormField<String>(
                            value: setorSelecionado,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: 'Setor / Departamento',
                              prefixIcon: const Icon(Icons.apartment_outlined),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            items: montarItens(setores),
                            onChanged: (value) {
                              setState(() {
                                setorSelecionado = value;
                              });
                            },
                          ),

                          const SizedBox(height: 28),

                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: saving ? null : entrarNoEstoque,
                              icon: saving
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.arrow_forward_rounded),
                              label: Text(
                                saving ? 'Entrando...' : 'Acessar Estoque',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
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
