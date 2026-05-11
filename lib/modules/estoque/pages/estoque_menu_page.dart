import 'package:flutter/material.dart';

class EstoqueMenuPage extends StatelessWidget {
  const EstoqueMenuPage({super.key});

  static const Color primary = Color(0xFF2F7E7B);
  static const Color secondary = Color(0xFF2B968E);
  static const Color background = Color(0xFFEAF2EF);
  static const Color textDark = Color(0xFF1F2D2D);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('Estoque'),
        backgroundColor: primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _HeaderCard(),

              const SizedBox(height: 16),

              _SectionTitle(
                title: 'Ações rápidas',
                subtitle: 'Movimentações e operações do estoque',
              ),

              const SizedBox(height: 12),

              _ResponsiveGrid(
                children: [
                  _MenuCard(
                    title: 'Entrada',
                    subtitle: 'Notas de entrada',
                    icon: Icons.input_rounded,
                    color: Colors.green,
                    onTap: () {},
                  ),
                  _MenuCard(
                    title: 'Saída',
                    subtitle: 'Notas de saída',
                    icon: Icons.output_rounded,
                    color: Colors.orange,
                    onTap: () {},
                  ),
                  _MenuCard(
                    title: 'Estoque',
                    subtitle: 'Consultar saldos',
                    icon: Icons.inventory_2_outlined,
                    color: primary,
                    onTap: () {},
                  ),
                  _MenuCard(
                    title: 'Dispensação',
                    subtitle: 'Dispensar medicamentos',
                    icon: Icons.medication_outlined,
                    color: Colors.blue,
                    onTap: () {},
                  ),
                ],
              ),

              const SizedBox(height: 20),

              _SectionTitle(
                title: 'Pedidos',
                subtitle: 'Acompanhe solicitações das unidades',
              ),

              const SizedBox(height: 12),

              _ResponsiveGrid(
                children: [
                  _StatusCard(
                    title: 'Abertos',
                    value: '0',
                    icon: Icons.mark_email_unread_outlined,
                    color: Colors.blueGrey,
                    onTap: () {},
                  ),
                  _StatusCard(
                    title: 'Pendentes',
                    value: '5',
                    icon: Icons.warning_amber_rounded,
                    color: Colors.orange,
                    onTap: () {},
                  ),
                  _StatusCard(
                    title: 'Atendidos',
                    value: '1136',
                    icon: Icons.check_circle_outline,
                    color: Colors.green,
                    onTap: () {},
                  ),
                  _StatusCard(
                    title: 'Finalizados',
                    value: '2372',
                    icon: Icons.done_all_rounded,
                    color: primary,
                    onTap: () {},
                  ),
                ],
              ),

              const SizedBox(height: 20),

              _SectionTitle(
                title: 'Produtos a vencer',
                subtitle: 'Alertas por validade dos lotes',
              ),

              const SizedBox(height: 12),

              _ResponsiveGrid(
                children: [
                  _StatusCard(
                    title: 'Vencidos',
                    value: '9',
                    icon: Icons.error_outline,
                    color: Colors.red,
                    onTap: () {},
                  ),
                  _StatusCard(
                    title: '15 dias',
                    value: '12',
                    icon: Icons.timer_outlined,
                    color: Colors.deepOrange,
                    onTap: () {},
                  ),
                  _StatusCard(
                    title: '30 dias',
                    value: '12',
                    icon: Icons.event_available_outlined,
                    color: Colors.amber.shade800,
                    onTap: () {},
                  ),
                  _StatusCard(
                    title: '60 dias',
                    value: '18',
                    icon: Icons.calendar_month_outlined,
                    color: Colors.teal,
                    onTap: () {},
                  ),
                ],
              ),

              const SizedBox(height: 20),

              _SectionTitle(
                title: 'Cadastros',
                subtitle: 'Produtos, grupos, fornecedores e locais',
              ),

              const SizedBox(height: 12),

              _ResponsiveGrid(
                children: [
                  _MenuCard(
                    title: 'Produtos',
                    subtitle: 'Medicamentos e materiais',
                    icon: Icons.medical_services_outlined,
                    color: primary,
                    onTap: () {},
                  ),
                  _MenuCard(
                    title: 'Grupos',
                    subtitle: 'Grupo e subgrupo',
                    icon: Icons.category_outlined,
                    color: Colors.indigo,
                    onTap: () {},
                  ),
                  _MenuCard(
                    title: 'Fornecedores',
                    subtitle: 'Cadastro de fornecedores',
                    icon: Icons.local_shipping_outlined,
                    color: Colors.brown,
                    onTap: () {},
                  ),
                  _MenuCard(
                    title: 'Locais',
                    subtitle: 'Farmácia, setores e departamentos',
                    icon: Icons.location_city_outlined,
                    color: Colors.purple,
                    onTap: () {},
                  ),
                ],
              ),

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [
            EstoqueMenuPage.primary,
            EstoqueMenuPage.secondary,
          ],
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.inventory_rounded,
            color: Colors.white,
            size: 38,
          ),
          SizedBox(height: 12),
          Text(
            'CAF - Estoque Central',
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Gerencie entradas, saídas, dispensações, lotes e validade dos produtos.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionTitle({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 5,
          height: 38,
          decoration: BoxDecoration(
            color: EstoqueMenuPage.primary,
            borderRadius: BorderRadius.circular(99),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: EstoqueMenuPage.textDark,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Color(0xFF667776),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;

  const _ResponsiveGrid({
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, constraints) {
        final width = constraints.maxWidth;

        int columns = 2;

        if (width >= 1100) {
          columns = 4;
        } else if (width >= 750) {
          columns = 3;
        }

        final itemWidth = (width - ((columns - 1) * 12)) / columns;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: children
              .map(
                (child) => SizedBox(
                  width: itemWidth,
                  child: child,
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _MenuCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _MenuCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _BaseCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _IconBox(icon: icon, color: color),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              color: EstoqueMenuPage.textDark,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(
              color: Color(0xFF667776),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _StatusCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _BaseCard(
      onTap: onTap,
      child: Row(
        children: [
          _IconBox(icon: icon, color: color),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  title,
                  style: const TextStyle(
                    color: EstoqueMenuPage.textDark,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BaseCard extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;

  const _BaseCard({
    required this.child,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 130),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFD6E4DE),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _IconBox extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _IconBox({
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Icon(
        icon,
        color: color,
        size: 26,
      ),
    );
  }
}