import 'package:flutter/material.dart';
import 'package:app_transporte/features/func_principal/domain/entities/linea_id_entity.dart';

class LineaInfoBottomSheet extends StatelessWidget {
  final LineaIdEntity linea;

  const LineaInfoBottomSheet({super.key, required this.linea});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Detalles de la Ruta",
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text('Linea ${linea.lineaCodigo ?? 'N/A'}'),
          const SizedBox(height: 8),
          Text('Distancia: ${_formatDistance(linea.distanciaTotal as int?)} km'),
          const SizedBox(height: 8),
          Text('Duración: ${_formatDuration(linea.duracionTotal as int?)} min'),
          const SizedBox(height: 8),
          Text('Puntos: ${linea.numeroPoints ?? 'N/A'}'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  String _formatDistance(int? distancia) {
    return distancia != null ? (distancia / 10000).toStringAsFixed(2) : 'N/A';
  }

  String _formatDuration(int? duracion) {
    return duracion != null ? (duracion / 1000).toStringAsFixed(2) : 'N/A';
  }
}