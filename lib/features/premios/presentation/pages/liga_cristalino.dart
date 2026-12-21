import 'package:alojario/features/jugador/domain/entities/liga.dart';
import 'package:alojario/features/jugador/presentation/state/jugador_controller.dart';
import 'package:flutter/material.dart';
import 'package:alojario/core/widgets/estado_contenido.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';

class LigaCristalinoPage extends StatefulWidget {
  const LigaCristalinoPage({super.key, this.control});
  final JugadorController? control;

  @override
  State<LigaCristalinoPage> createState() => _LigaCristalinoPageState();
}

class _LigaCristalinoPageState extends State<LigaCristalinoPage> {
  late final _control = widget.control ?? AppDependencies.jugadorController;
  late Future<Liga>? _consulta = _control.conectadoANube
      ? _control.consultarLiga()
      : null;

  @override
  Widget build(BuildContext context) => FutureBuilder<Liga>(
    future: _consulta,
    builder: (context, snapshot) {
      final solicitud = _consulta;
      final liga = snapshot.data;
      return AlojarioPage(
        titulo: 'Liga Río Cristalino',
        barraInferior: true,
        pestanaActiva: 3,
        subtitulo: '¡Compite cuidando el agua!',
        children: [
          if (!_control.conectadoANube) ...[
            _misPuntos(_control.puntosLiga, null),
            const SizedBox(height: 16),
            const Text(
              'La clasificación requiere una conexión a Supabase. En la demostración solo ves tus puntos locales.',
              textAlign: TextAlign.center,
            ),
          ] else if (snapshot.connectionState != ConnectionState.done)
            const EstadoContenido(EstadoVista.carga, 'Consultando la liga…')
          else ...[
            if (snapshot.hasError || liga == null)
              EstadoContenido.fallo(
                snapshot.error,
                'No se pudo consultar la liga.',
              )
            else ...[
              _misPuntos(liga.puntos, liga.puesto),
              const SizedBox(height: 18),
              AlojarioCard(
                child: Column(
                  children: [
                    const Text(
                      'MEJORES PUNTAJES',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: AppColors.azulOscuro,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (liga.podio.isEmpty)
                      const EstadoContenido(
                        EstadoVista.vacio,
                        'Aún no hay puntajes en la liga. ¡Completa una misión para participar!',
                      )
                    else ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (liga.podio.length > 1)
                            _puesto(liga, 2, 110, AppColors.fondo),
                          _puesto(liga, 1, 146, AppColors.recompensa),
                          if (liga.podio.length > 2)
                            _puesto(liga, 3, 88, AppColors.juegos),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Los empates comparten puesto. Solo mostramos puntos para cuidar la privacidad de todos.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () {
                if (_consulta != solicitud) return;
                final consulta = _control.consultarLiga();
                setState(() {
                  _consulta = consulta;
                });
              },
              icon: const Icon(Icons.refresh),
              label: Text(snapshot.hasError ? 'Reintentar' : 'Actualizar liga'),
            ),
          ],
        ],
      );
    },
  );

  Widget _misPuntos(int puntos, int? puesto) => AlojarioCard(
    color: AppColors.azulOscuro,
    child: Column(
      children: [
        Text(
          puesto == null ? 'TUS PUNTOS' : 'TU PUESTO · #$puesto',
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        Text(
          '$puntos puntos',
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: AppColors.recompensa,
          ),
        ),
        if (_control.conectadoANube && puesto == null)
          const Text(
            'Gana tus primeros puntos para entrar en la liga.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white),
          ),
      ],
    ),
  );

  Widget _puesto(Liga liga, int puesto, double alto, Color color) => Expanded(
    child: Column(
      children: [
        if (puesto == liga.puesto) const Chip(label: Text('Tú')),
        const Icon(
          Icons.emoji_events_outlined,
          color: AppColors.azulOscuro,
          size: 36,
        ),
        const SizedBox(height: 6),
        Container(
          constraints: BoxConstraints(minHeight: alto),
          padding: const EdgeInsets.all(6),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '#$puesto',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.texto,
                ),
              ),
              FittedBox(
                child: Text(
                  '${liga.podio[puesto - 1]} ★',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.texto,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
