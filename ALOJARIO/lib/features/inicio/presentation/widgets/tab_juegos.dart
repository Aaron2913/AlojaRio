import 'package:alojario/features/jugador/presentation/state/jugador_controller.dart';
import 'package:flutter/material.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import 'cabecera_aventura.dart';

/// Frame 19. Arcade navegable: todos los minijuegos enlazados.
class TabJuegos extends StatelessWidget {
  final JugadorController control;
  const TabJuegos({
    required this.control,
    super.key,
    required this.abrirJuego,
    this.abrirNivel,
    this.completadas = const [],
    this.cobradas = const [],
    this.recordsTrivia = const {},
  });
  final ValueChanged<String> abrirJuego;
  final void Function(JuegoNivel, int)? abrirNivel;

  Future<void> _elegir(BuildContext context, JuegoNivel juego) async {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    final elegido = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Text(
              juego.titulo,
              style: Theme.of(
                ctx,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            for (int n = 1; n <= ProgressionNiveles.maximo; n++)
              _fila(ctx, juego, n),
          ],
        ),
      ),
    );
    if (context.mounted && elegido != null) abrirNivel?.call(juego, elegido);
  }

  Widget _fila(BuildContext context, JuegoNivel juego, int n) {
    final id = juego.actividad(n);
    final completo = completadas.contains(id);
    final abierto = juego.disponible(n, completadas);
    final cobrado = ProgressionNiveles.cobrada(id, cobradas);
    final record = recordsTrivia[id];
    return ListTile(
      key: Key('nivel_${juego.name}_$n'),
      enabled: abierto,
      leading: Icon(
        completo
            ? Icons.check_circle
            : abierto
            ? Icons.play_circle
            : Icons.lock_outline,
      ),
      title: Text('Nivel $n · ${ProgressionNiveles.dificultad(n)}'),
      subtitle: Text(
        !abierto
            ? 'Completa el nivel anterior'
            : completo
            ? record == null
                  ? 'Completado · Volver a jugar'
                  : 'Récord de aciertos · $record · Volver a jugar'
            : cobrado
            ? 'Premio cobrado'
            : '+${control.catalogo.premio(id)} gotitas',
      ),
      onTap: abierto ? () => Navigator.pop(context, n) : null,
    );
  }

  final List<String> completadas;

  final List<String> cobradas;
  final Map<String, int> recordsTrivia;
  String nivel(JuegoNivel juego) =>
      'Nivel ${juego.siguiente(completadas)} de ${ProgressionNiveles.maximo}';

  String premio(JuegoNivel juego) {
    final actual = juego.siguiente(completadas);
    final id = juego.actividad(actual);
    if (completadas.contains(id)) return 'Completado ✓';
    if (ProgressionNiveles.cobrada(id, cobradas)) return 'Premio cobrado';
    return '+${control.catalogo.premio(id)} 💧';
  }

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: [
      CabeceraAventura(
        control: control,
        titulo: '¡Hora de jugar!',
        subtitulo: 'Juega, aprende y gana gotas',
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Material(
              color: AppColors.azulOscuro,
              borderRadius: BorderRadius.circular(26),
              child: InkWell(
                onTap: () => abrirJuego('clasificacion'),
                borderRadius: BorderRadius.circular(26),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CLASIFICA RESIDUOS',
                        style: TextStyle(
                          color: AppColors.recompensa,
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        '¡Protege al río!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${premio(JuegoNivel.clasificacion)} · ¡JUEGA YA!',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 17),
            Row(
              children: [
                Expanded(
                  child: TarjetaJuego(
                    icono: Icons.water_drop_outlined,
                    titulo: 'Limpia el río',
                    subtitulo: nivel(JuegoNivel.limpieza),
                    elegir: abrirNivel == null
                        ? null
                        : () => _elegir(context, JuegoNivel.limpieza),
                    premio: premio(JuegoNivel.limpieza),
                    color: AppColors.naturaleza,
                    onTap: () => abrirJuego('limpieza'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TarjetaJuego(
                    icono: Icons.check_circle_outline,
                    titulo: 'Mito o verdad',
                    subtitulo: nivel(JuegoNivel.mito),
                    elegir: abrirNivel == null
                        ? null
                        : () => _elegir(context, JuegoNivel.mito),
                    premio: premio(JuegoNivel.mito),
                    color: const Color(0xFFD6C8FF),
                    onTap: () => abrirJuego('mito'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TarjetaJuego(
                    icono: Icons.favorite_border,
                    titulo: 'Memoria',
                    subtitulo: nivel(JuegoNivel.memoria),
                    elegir: abrirNivel == null
                        ? null
                        : () => _elegir(context, JuegoNivel.memoria),
                    premio: premio(JuegoNivel.memoria),
                    color: const Color(0xFFFDD3C2),
                    onTap: () => abrirJuego('memoria'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TarjetaJuego(
                    icono: Icons.text_fields,
                    titulo: 'Sopa de letras',
                    subtitulo: nivel(JuegoNivel.sopa),
                    premio: premio(JuegoNivel.sopa),
                    color: const Color(0xFFCDEAFE),
                    onTap: () => abrirJuego('sopa'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TarjetaJuego(
                    icono: Icons.grid_on,
                    titulo: 'Crucigrama',
                    subtitulo: nivel(JuegoNivel.crucigrama),
                    elegir: abrirNivel == null
                        ? null
                        : () => _elegir(context, JuegoNivel.crucigrama),
                    premio: premio(JuegoNivel.crucigrama),
                    color: AppColors.recompensa,
                    onTap: () => abrirJuego('crucigrama'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TarjetaJuego(
                    icono: Icons.recycling,
                    titulo: 'Clasifica residuos',
                    subtitulo: nivel(JuegoNivel.clasificacion),
                    elegir: abrirNivel == null
                        ? null
                        : () => _elegir(context, JuegoNivel.clasificacion),
                    premio: premio(JuegoNivel.clasificacion),
                    color: AppColors.naturaleza,
                    onTap: () => abrirJuego('clasificacion'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TarjetaJuego(
                    icono: Icons.quiz,
                    titulo: 'Trivia del agua',
                    subtitulo: nivel(JuegoNivel.trivia),
                    elegir: abrirNivel == null
                        ? null
                        : () => _elegir(context, JuegoNivel.trivia),
                    premio: premio(JuegoNivel.trivia),
                    color: AppColors.juegos,
                    onTap: () => abrirJuego('trivia'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TarjetaJuego(
                    icono: Icons.school_outlined,
                    titulo: 'Trivia clásica',
                    subtitulo: '5 preguntas',
                    premio:
                        cobradas.contains(ProgressionNiveles.triviaClasica) ||
                            completadas.contains(
                              ProgressionNiveles.triviaClasica,
                            )
                        ? 'Completado ✓'
                        : '+${control.catalogo.premio(ProgressionNiveles.triviaClasica)} 💧',
                    color: AppColors.fondo,
                    onTap: () => abrirJuego('clasica'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TarjetaJuego(
              icono: Icons.thunderstorm_outlined,
              titulo: JuegoNivel.sauces.titulo,
              subtitulo: nivel(JuegoNivel.sauces),
              premio: premio(JuegoNivel.sauces),
              color: AppColors.fondo,
              onTap: () => abrirJuego('sauces'),
            ),
            const SizedBox(height: 21),
          ],
        ),
      ),
    ],
  );
}

class TarjetaJuego extends StatelessWidget {
  const TarjetaJuego({
    super.key,
    required this.icono,
    required this.titulo,
    required this.subtitulo,
    required this.premio,
    required this.color,
    required this.onTap,
    this.elegir,
  });
  final IconData icono;
  final String titulo, subtitulo, premio;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback? elegir;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(24),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: color,
              child: Icon(icono, color: AppColors.texto, size: 29),
            ),
            const SizedBox(height: 12),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: AppColors.texto,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitulo,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: AppColors.azulOscuro),
            ),
            const SizedBox(height: 9),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.fondo,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                premio,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                  color: AppColors.azulOscuro,
                ),
              ),
            ),
            if (elegir != null)
              TextButton(
                key: Key('elegir_$titulo'),
                onPressed: elegir,
                child: const Text('Ver niveles'),
              ),
          ],
        ),
      ),
    ),
  );
}
