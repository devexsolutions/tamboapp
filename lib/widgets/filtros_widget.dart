import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/api_pedidos_provider.dart';

class FiltrosWidget extends StatelessWidget {
  const FiltrosWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final isWeb = MediaQuery.of(context).size.width > 600;

    return Consumer<ApiPedidosProvider>(
      builder: (context, provider, child) {
        if (isWeb) {
          return _buildWebLayout(context, provider);
        } else {
          return _buildMobileLayout(context, provider);
        }
      },
    );
  }

  Widget _buildWebLayout(BuildContext context, ApiPedidosProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Filtros por estado en web (sin scroll horizontal)
        Text(
          'Filtrar por estado:',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildFiltroChip(
              context,
              'Todos',
              'todos',
              provider.filtroEstado,
              (valor) => provider.aplicarFiltroEstado(valor),
            ),
            _buildFiltroChip(
              context,
              'Preparando',
              'preparando',
              provider.filtroEstado,
              (valor) => provider.aplicarFiltroEstado(valor),
            ),
            _buildFiltroChip(
              context,
              'En Reparto',
              'en_reparto',
              provider.filtroEstado,
              (valor) => provider.aplicarFiltroEstado(valor),
            ),
            _buildFiltroChip(
              context,
              'Listo Recogida',
              'listo_recogida',
              provider.filtroEstado,
              (valor) => provider.aplicarFiltroEstado(valor),
            ),
            _buildFiltroChip(
              context,
              'Entregado',
              'entregado',
              provider.filtroEstado,
              (valor) => provider.aplicarFiltroEstado(valor),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Filtros por tipo de entrega en web
        Text(
          'Filtrar por tipo de entrega:',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildFiltroChip(
              context,
              'Todas las entregas',
              'todos',
              provider.filtroTipoEntrega,
              (valor) => provider.aplicarFiltroTipoEntrega(valor),
              icon: Icons.all_inclusive,
            ),
            const SizedBox(width: 8),
            _buildFiltroChip(
              context,
              'Domicilio',
              'domicilio',
              provider.filtroTipoEntrega,
              (valor) => provider.aplicarFiltroTipoEntrega(valor),
              icon: Icons.home_outlined,
            ),
            const SizedBox(width: 8),
            _buildFiltroChip(
              context,
              'Recogida',
              'recogida_tienda',
              provider.filtroTipoEntrega,
              (valor) => provider.aplicarFiltroTipoEntrega(valor),
              icon: Icons.store_outlined,
            ),
            const SizedBox(width: 8),
            _buildFiltroChip(
              context,
              'Express',
              'domicilio_express',
              provider.filtroTipoEntrega,
              (valor) => provider.aplicarFiltroTipoEntrega(valor),
              icon: Icons.flash_on_outlined,
            ),
          ],
        ),

        // Botón limpiar filtros
        if (provider.filtroEstado != 'todos' ||
            provider.filtroTipoEntrega != 'todos' ||
            provider.busqueda.isNotEmpty) ...[
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: () => provider.limpiarFiltros(),
              icon: const Icon(Icons.clear_all, size: 16),
              label: const Text('Limpiar filtros'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[100],
                foregroundColor: Colors.grey[700],
                elevation: 0,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMobileLayout(BuildContext context, ApiPedidosProvider provider) {
    return Column(
      children: [
        // Filtros por estado
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFiltroChip(
                context,
                'Todos',
                'todos',
                provider.filtroEstado,
                (valor) => provider.aplicarFiltroEstado(valor),
              ),
              const SizedBox(width: 8),
              _buildFiltroChip(
                context,
                'Preparando',
                'preparando',
                provider.filtroEstado,
                (valor) => provider.aplicarFiltroEstado(valor),
              ),
              const SizedBox(width: 8),
              _buildFiltroChip(
                context,
                'En Reparto',
                'en_reparto',
                provider.filtroEstado,
                (valor) => provider.aplicarFiltroEstado(valor),
              ),
              const SizedBox(width: 8),
              _buildFiltroChip(
                context,
                'Listo Recogida',
                'listo_recogida',
                provider.filtroEstado,
                (valor) => provider.aplicarFiltroEstado(valor),
              ),
              const SizedBox(width: 8),
              _buildFiltroChip(
                context,
                'Entregado',
                'entregado',
                provider.filtroEstado,
                (valor) => provider.aplicarFiltroEstado(valor),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Filtros por tipo de entrega
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFiltroChip(
                context,
                'Todas las entregas',
                'todos',
                provider.filtroTipoEntrega,
                (valor) => provider.aplicarFiltroTipoEntrega(valor),
                icon: Icons.all_inclusive,
              ),
              const SizedBox(width: 8),
              _buildFiltroChip(
                context,
                'Domicilio',
                'domicilio',
                provider.filtroTipoEntrega,
                (valor) => provider.aplicarFiltroTipoEntrega(valor),
                icon: Icons.home_outlined,
              ),
              const SizedBox(width: 8),
              _buildFiltroChip(
                context,
                'Recogida',
                'recogida_tienda',
                provider.filtroTipoEntrega,
                (valor) => provider.aplicarFiltroTipoEntrega(valor),
                icon: Icons.store_outlined,
              ),
              const SizedBox(width: 8),
              _buildFiltroChip(
                context,
                'Express',
                'domicilio_express',
                provider.filtroTipoEntrega,
                (valor) => provider.aplicarFiltroTipoEntrega(valor),
                icon: Icons.flash_on_outlined,
              ),
            ],
          ),
        ),

        // Botón limpiar filtros para móvil
        if (provider.filtroEstado != 'todos' ||
            provider.filtroTipoEntrega != 'todos' ||
            provider.busqueda.isNotEmpty) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => provider.limpiarFiltros(),
              icon: const Icon(Icons.clear_all, size: 16),
              label: const Text('Limpiar filtros'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[100],
                foregroundColor: Colors.grey[700],
                elevation: 0,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFiltroChip(
    BuildContext context,
    String label,
    String value,
    String currentValue,
    Function(String) onSelected, {
    IconData? icon,
  }) {
    final isSelected = currentValue == value;
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16),
            const SizedBox(width: 4),
          ],
          Text(label),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        onSelected(value);
      },
      backgroundColor: Colors.grey[100],
      selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
      checkmarkColor: Theme.of(context).primaryColor,
      labelStyle: TextStyle(
        color: isSelected ? Theme.of(context).primaryColor : Colors.grey[700],
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }
}
