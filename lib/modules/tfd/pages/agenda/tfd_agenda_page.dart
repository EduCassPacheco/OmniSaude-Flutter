import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../models/tfd_agenda_item_model.dart';
import '../../services/tfd_service.dart';
import '../../widgets/tfd_formatters.dart';
import 'tfd_agenda_detail_page.dart';
import 'tfd_agenda_form_page.dart';

class TfdAgendaPage extends StatefulWidget {
  const TfdAgendaPage({super.key});

  @override
  State<TfdAgendaPage> createState() => _TfdAgendaPageState();
}

class _TfdAgendaPageState extends State<TfdAgendaPage> {
  final TfdService service = TfdService();
  final TextEditingController buscaController = TextEditingController();
  final TextEditingController dataSaidaController = TextEditingController();

  bool loading = true;
  List<TfdAgendaItemModel> itens = [];
  int? situacaoSelecionada;

  int paginaAtual = 1;
  int itensPorPagina = 6;

  @override
  void initState() {
    super.initState();
    carregarAgenda();
  }

  @override
  void dispose() {
    buscaController.dispose();
    dataSaidaController.dispose();
    super.dispose();
  }

  Future<void> carregarAgenda() async {
    try {
      setState(() => loading = true);

      final lista = await service.getAgenda(
        busca: buscaController.text.trim(),
        dataSaida: _dataBrasilParaApi(dataSaidaController.text),
        situacao: situacaoSelecionada,
      );

      if (!mounted) return;

      setState(() {
        itens = lista;
        paginaAtual = 1;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao carregar agenda do TFD: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  String? _dataBrasilParaApi(String text) {
    final value = text.trim();
    if (value.isEmpty) return null;

    final parts = value.split('/');
    if (parts.length != 3) return value;

    return '${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}';
  }

  Future<void> _selecionarData() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked == null) return;

    dataSaidaController.text =
        '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
  }

  Color _situacaoColor(TfdAgendaItemModel item) {
    if (!item.statusAgenda) return Colors.grey.shade700;

    switch (item.situacao) {
      case 0:
        return const Color(0xFFC25A29);
      case 2:
        return const Color(0xFF8F5B00);
      default:
        return const Color(0xFF237A57);
    }
  }

  String _situacaoLabel(TfdAgendaItemModel item) {
    final base = item.situacaoDescricao ?? 'Sem situação';
    if (!item.statusAgenda) return 'Inativa';
    return base;
  }

  Future<void> _abrirNovaAgenda() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const TfdAgendaFormPage()),
    );

    if (created == true && mounted) {
      await carregarAgenda();
    }
  }

  Future<void> _abrirDetalhe(TfdAgendaItemModel item) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => TfdAgendaDetailPage(idAgenda: item.id)),
    );

    if (updated == true && mounted) {
      await carregarAgenda();
    }
  }

  Future<void> _editarAgenda(TfdAgendaItemModel item) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => TfdAgendaFormPage(idAgenda: item.id)),
    );

    if (updated == true && mounted) {
      await carregarAgenda();
    }
  }

  void _limparFiltros() {
    buscaController.clear();
    dataSaidaController.clear();
    setState(() {
      situacaoSelecionada = null;
      paginaAtual = 1;
    });
    carregarAgenda();
  }

  int get totalPaginas {
    if (itens.isEmpty) return 1;
    return (itens.length / itensPorPagina).ceil();
  }

  List<TfdAgendaItemModel> get itensPaginados {
    if (itens.isEmpty) return [];
    final inicio = (paginaAtual - 1) * itensPorPagina;
    final fim = math.min(inicio + itensPorPagina, itens.length);
    return itens.sublist(inicio, fim);
  }

  void _irParaPagina(int pagina) {
    if (pagina < 1 || pagina > totalPaginas) return;
    setState(() => paginaAtual = pagina);
  }

  @override
  Widget build(BuildContext context) {
    final totalConfirmados = itens
        .where((item) => item.statusAgenda && (item.situacao ?? 1) == 1)
        .length;

    final totalComAcompanhante = itens
        .where((item) => item.acompanhante)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Agenda TFD'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirNovaAgenda,
        label: const Text('Nova agenda'),
        icon: const Icon(Icons.add_road_outlined),
      ),
      body: SafeArea(
        child: Container(
          color: const Color(0xFFEAF2EF),
          child: Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: carregarAgenda,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _HeroCard(
                        onAtualizar: carregarAgenda,
                        onNovaAgenda: _abrirNovaAgenda,
                      ),
                      const SizedBox(height: 16),
                      _FiltrosCard(
                        buscaController: buscaController,
                        dataSaidaController: dataSaidaController,
                        situacaoSelecionada: situacaoSelecionada,
                        onSelecionarData: _selecionarData,
                        onLimpar: _limparFiltros,
                        onBuscar: carregarAgenda,
                        onSituacaoChanged: (value) {
                          setState(() => situacaoSelecionada = value);
                        },
                      ),
                      const SizedBox(height: 16),
                      _StatsSection(
                        viagensEncontradas: itens.length,
                        confirmadas: totalConfirmados,
                        comAcompanhante: totalComAcompanhante,
                      ),
                      const SizedBox(height: 16),
                      _ListaSection(
                        loading: loading,
                        itens: itens,
                        itensPaginados: itensPaginados,
                        paginaAtual: paginaAtual,
                        totalPaginas: totalPaginas,
                        itensPorPagina: itensPorPagina,
                        onPaginaAnterior: paginaAtual > 1
                            ? () => _irParaPagina(paginaAtual - 1)
                            : null,
                        onProximaPagina: paginaAtual < totalPaginas
                            ? () => _irParaPagina(paginaAtual + 1)
                            : null,
                        onItensPorPaginaChanged: (value) {
                          if (value == null) return;
                          setState(() {
                            itensPorPagina = value;
                            paginaAtual = 1;
                          });
                        },
                        onIrParaPagina: _irParaPagina,
                        onNovaAgenda: _abrirNovaAgenda,
                        onRefresh: carregarAgenda,
                        situacaoColorBuilder: _situacaoColor,
                        situacaoLabelBuilder: _situacaoLabel,
                        onDetalhes: _abrirDetalhe,
                        onEditar: _editarAgenda,
                      ),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final VoidCallback onAtualizar;
  final VoidCallback onNovaAgenda;

  const _HeroCard({required this.onAtualizar, required this.onNovaAgenda});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF2F7E7B), Color(0xFF2B968E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final desktop = constraints.maxWidth >= 900;

          final textPart = const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.calendar_month_rounded, color: Colors.white, size: 34),
              SizedBox(height: 12),
              Text(
                'Agenda de viagens TFD',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Gerencie saídas, retornos, veículos e acompanhantes em celular e desktop.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
            ],
          );

          final buttons = Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              OutlinedButton.icon(
                onPressed: onAtualizar,
                icon: const Icon(Icons.refresh),
                label: const Text('Atualizar'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white54),
                ),
              ),
              ElevatedButton.icon(
                onPressed: onNovaAgenda,
                icon: const Icon(Icons.add),
                label: const Text('Agendar viagem'),
              ),
            ],
          );

          if (desktop) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: textPart),
                const SizedBox(width: 16),
                Flexible(
                  child: Align(alignment: Alignment.topRight, child: buttons),
                ),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [textPart, const SizedBox(height: 16), buttons],
          );
        },
      ),
    );
  }
}

class _FiltrosCard extends StatelessWidget {
  final TextEditingController buscaController;
  final TextEditingController dataSaidaController;
  final int? situacaoSelecionada;
  final Future<void> Function() onSelecionarData;
  final VoidCallback onLimpar;
  final VoidCallback onBuscar;
  final ValueChanged<int?> onSituacaoChanged;

  const _FiltrosCard({
    required this.buscaController,
    required this.dataSaidaController,
    required this.situacaoSelecionada,
    required this.onSelecionarData,
    required this.onLimpar,
    required this.onBuscar,
    required this.onSituacaoChanged,
  });

  @override
  Widget build(BuildContext context) {
    return _CardBase(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Filtros da agenda',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Text(
            'Pesquise por paciente, destino, motorista, placa e refine a programação por data e situação.',
            style: TextStyle(color: Color(0xFF667776)),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              if (w >= 1000) {
                return Row(
                  children: [
                    Expanded(child: _campoBusca()),
                    const SizedBox(width: 12),
                    Expanded(child: _campoData()),
                    const SizedBox(width: 12),
                    Expanded(child: _campoSituacao()),
                  ],
                );
              }

              if (w >= 650) {
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: _campoBusca()),
                        const SizedBox(width: 12),
                        Expanded(child: _campoData()),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _campoSituacao(),
                  ],
                );
              }

              return Column(
                children: [
                  _campoBusca(),
                  const SizedBox(height: 12),
                  _campoData(),
                  const SizedBox(height: 12),
                  _campoSituacao(),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 500) {
                return Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: onLimpar,
                        child: const Text('Limpar'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: onBuscar,
                        icon: const Icon(Icons.search),
                        label: const Text('Buscar agenda'),
                      ),
                    ),
                  ],
                );
              }

              return Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: onLimpar,
                    child: const Text('Limpar'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: onBuscar,
                    icon: const Icon(Icons.search),
                    label: const Text('Buscar agenda'),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _campoBusca() {
    return TextField(
      controller: buscaController,
      onSubmitted: (_) => onBuscar(),
      decoration: const InputDecoration(
        labelText: 'Buscar',
        hintText: 'Paciente, CPF, destino, motorista ou placa',
        prefixIcon: Icon(Icons.search),
      ),
    );
  }

  Widget _campoData() {
    return TextField(
      controller: dataSaidaController,
      readOnly: true,
      onTap: onSelecionarData,
      decoration: const InputDecoration(
        labelText: 'Data de saída',
        hintText: 'dd/MM/aaaa',
        suffixIcon: Icon(Icons.calendar_today_outlined),
      ),
    );
  }

  Widget _campoSituacao() {
    return DropdownButtonFormField<int?>(
      value: situacaoSelecionada,
      onChanged: onSituacaoChanged,
      decoration: const InputDecoration(labelText: 'Situação'),
      items: const [
        DropdownMenuItem<int?>(value: null, child: Text('Todas')),
        DropdownMenuItem<int?>(value: 1, child: Text('Confirmado')),
        DropdownMenuItem<int?>(value: 2, child: Text('Reagendar')),
        DropdownMenuItem<int?>(value: 0, child: Text('Cancelado/Desistiu')),
      ],
    );
  }
}

class _StatsSection extends StatelessWidget {
  final int viagensEncontradas;
  final int confirmadas;
  final int comAcompanhante;

  const _StatsSection({
    required this.viagensEncontradas,
    required this.confirmadas,
    required this.comAcompanhante,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        if (w >= 1000) {
          return Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Viagens encontradas',
                  value: viagensEncontradas.toString(),
                  icon: Icons.route_outlined,
                  accent: const Color(0xFF1F9387),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: 'Confirmadas',
                  value: confirmadas.toString(),
                  icon: Icons.check_circle_outline,
                  accent: const Color(0xFF237A57),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: 'Com acompanhante',
                  value: comAcompanhante.toString(),
                  icon: Icons.groups_2_outlined,
                  accent: const Color(0xFF7A5E1F),
                ),
              ),
            ],
          );
        }

        return Column(
          children: [
            _StatCard(
              label: 'Viagens encontradas',
              value: viagensEncontradas.toString(),
              icon: Icons.route_outlined,
              accent: const Color(0xFF1F9387),
            ),
            const SizedBox(height: 12),
            _StatCard(
              label: 'Confirmadas',
              value: confirmadas.toString(),
              icon: Icons.check_circle_outline,
              accent: const Color(0xFF237A57),
            ),
            const SizedBox(height: 12),
            _StatCard(
              label: 'Com acompanhante',
              value: comAcompanhante.toString(),
              icon: Icons.groups_2_outlined,
              accent: const Color(0xFF7A5E1F),
            ),
          ],
        );
      },
    );
  }
}

class _ListaSection extends StatelessWidget {
  final bool loading;
  final List<TfdAgendaItemModel> itens;
  final List<TfdAgendaItemModel> itensPaginados;
  final int paginaAtual;
  final int totalPaginas;
  final int itensPorPagina;
  final VoidCallback? onPaginaAnterior;
  final VoidCallback? onProximaPagina;
  final ValueChanged<int?> onItensPorPaginaChanged;
  final ValueChanged<int> onIrParaPagina;
  final VoidCallback onNovaAgenda;
  final Color Function(TfdAgendaItemModel) situacaoColorBuilder;
  final String Function(TfdAgendaItemModel) situacaoLabelBuilder;
  final Future<void> Function(TfdAgendaItemModel) onDetalhes;
  final Future<void> Function(TfdAgendaItemModel) onEditar;
  final Future<void> Function() onRefresh;

  const _ListaSection({
    required this.loading,
    required this.itens,
    required this.itensPaginados,
    required this.paginaAtual,
    required this.totalPaginas,
    required this.itensPorPagina,
    required this.onPaginaAnterior,
    required this.onProximaPagina,
    required this.onItensPorPaginaChanged,
    required this.onIrParaPagina,
    required this.onNovaAgenda,
    required this.situacaoColorBuilder,
    required this.situacaoLabelBuilder,
    required this.onDetalhes,
    required this.onEditar,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return _CardBase(
      child: loading
          ? const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          : itens.isEmpty
          ? _EmptyAgenda(onNovaAgenda: onNovaAgenda)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BarraPaginacaoSuperior(
                  paginaAtual: paginaAtual,
                  totalPaginas: totalPaginas,
                  totalItens: itens.length,
                  itensPorPagina: itensPorPagina,
                  onPaginaAnterior: onPaginaAnterior,
                  onProximaPagina: onProximaPagina,
                  onItensPorPaginaChanged: onItensPorPaginaChanged,
                ),
                const SizedBox(height: 16),
                ...itensPaginados.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _AgendaCard(
                      item: item,
                      situacaoColor: situacaoColorBuilder(item),
                      situacaoLabel: situacaoLabelBuilder(item),
                      onDetalhes: () => onDetalhes(item),
                      onEditar: () => onEditar(item),
                    ),
                  ),
                ),
                _PaginacaoInferior(
                  paginaAtual: paginaAtual,
                  totalPaginas: totalPaginas,
                  onIrParaPagina: onIrParaPagina,
                ),
              ],
            ),
    );
  }
}

class _CardBase extends StatelessWidget {
  final Widget child;

  const _CardBase({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD6E4DE)),
      ),
      child: child,
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD6E4DE)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: accent.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: accent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(label, style: const TextStyle(color: Color(0xFF667776))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AgendaCard extends StatelessWidget {
  final TfdAgendaItemModel item;
  final Color situacaoColor;
  final String situacaoLabel;
  final VoidCallback onDetalhes;
  final VoidCallback onEditar;

  const _AgendaCard({
    required this.item,
    required this.situacaoColor,
    required this.situacaoLabel,
    required this.onDetalhes,
    required this.onEditar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD6E4DE)),
        color: const Color(0xFFF8FCFA),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.pacienteNome ?? 'Paciente sem nome',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Fila #${item.idTfdFila ?? '-'}',
                      style: const TextStyle(color: Color(0xFF5A6C6B)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _StatusPill(label: situacaoLabel, color: situacaoColor),
            ],
          ),
          const SizedBox(height: 14),
          _InfoRow(
            icon: Icons.calendar_today,
            text:
                '${TfdFormatters.date(item.dataSaida)} às ${TfdFormatters.time(item.horaSaida)}',
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.location_on,
            text: item.destinoDescricao ?? 'Destino não informado',
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.directions_bus,
            text: item.veiculoDescricao ?? 'Veículo pendente',
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.person_outline,
            text: item.motoristaNome ?? 'Motorista não informado',
          ),
          if (item.acompanhante) ...[
            const SizedBox(height: 8),
            const _InfoRow(
              icon: Icons.groups_2_outlined,
              text: 'Com acompanhante',
            ),
          ],
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 500) {
                return Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: onDetalhes,
                        icon: const Icon(Icons.visibility),
                        label: const Text('Detalhes'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: onEditar,
                        icon: const Icon(Icons.edit),
                        label: const Text('Editar'),
                      ),
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onDetalhes,
                      icon: const Icon(Icons.visibility),
                      label: const Text('Detalhes'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onEditar,
                      icon: const Icon(Icons.edit),
                      label: const Text('Editar'),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF297374)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _EmptyAgenda extends StatelessWidget {
  final VoidCallback onNovaAgenda;

  const _EmptyAgenda({required this.onNovaAgenda});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Column(
        children: [
          const Icon(
            Icons.calendar_today_outlined,
            size: 52,
            color: Color(0xFF7B8D8B),
          ),
          const SizedBox(height: 16),
          const Text(
            'Nenhuma agenda encontrada',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          const Text(
            'Ajuste os filtros ou crie a primeira programação de viagem para este estabelecimento.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF667776)),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onNovaAgenda,
            icon: const Icon(Icons.add),
            label: const Text('Criar agenda'),
          ),
        ],
      ),
    );
  }
}

class _BarraPaginacaoSuperior extends StatelessWidget {
  final int paginaAtual;
  final int totalPaginas;
  final int totalItens;
  final int itensPorPagina;
  final VoidCallback? onPaginaAnterior;
  final VoidCallback? onProximaPagina;
  final ValueChanged<int?> onItensPorPaginaChanged;

  const _BarraPaginacaoSuperior({
    required this.paginaAtual,
    required this.totalPaginas,
    required this.totalItens,
    required this.itensPorPagina,
    required this.onPaginaAnterior,
    required this.onProximaPagina,
    required this.onItensPorPaginaChanged,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compacta = constraints.maxWidth < 760;

        final info = Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            Text(
              'Total: $totalItens registros',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            DropdownButton<int>(
              value: itensPorPagina,
              items: const [
                DropdownMenuItem(value: 4, child: Text('4 por página')),
                DropdownMenuItem(value: 6, child: Text('6 por página')),
                DropdownMenuItem(value: 8, child: Text('8 por página')),
                DropdownMenuItem(value: 10, child: Text('10 por página')),
              ],
              onChanged: onItensPorPaginaChanged,
            ),
          ],
        );

        final nav = Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            OutlinedButton.icon(
              onPressed: onPaginaAnterior,
              icon: const Icon(Icons.chevron_left),
              label: const Text('Anterior'),
            ),
            Text('Página $paginaAtual de $totalPaginas'),
            OutlinedButton.icon(
              onPressed: onProximaPagina,
              icon: const Icon(Icons.chevron_right),
              label: const Text('Próxima'),
            ),
          ],
        );

        if (compacta) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [info, const SizedBox(height: 12), nav],
          );
        }

        return Row(
          children: [
            Expanded(child: info),
            nav,
          ],
        );
      },
    );
  }
}

class _PaginacaoInferior extends StatelessWidget {
  final int paginaAtual;
  final int totalPaginas;
  final ValueChanged<int> onIrParaPagina;

  const _PaginacaoInferior({
    required this.paginaAtual,
    required this.totalPaginas,
    required this.onIrParaPagina,
  });

  @override
  Widget build(BuildContext context) {
    final paginas =
        totalPaginas <= 7
              ? List.generate(totalPaginas, (i) => i + 1)
              : <int>[
                  1,
                  for (
                    int i = math.max(2, paginaAtual - 2);
                    i <= math.min(totalPaginas - 1, paginaAtual + 2);
                    i++
                  )
                    i,
                  totalPaginas,
                ].toSet().toList()
          ..sort();

    return Center(
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: paginas.map((pagina) {
          final selecionada = pagina == paginaAtual;
          return InkWell(
            onTap: () => onIrParaPagina(pagina),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selecionada ? const Color(0xFF2F7E7B) : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFD6E4DE)),
              ),
              child: Text(
                '$pagina',
                style: TextStyle(
                  color: selecionada ? Colors.white : const Color(0xFF294443),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
