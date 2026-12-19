import 'package:flutter/material.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import 'cabecera_aventura.dart';

/// Frame 19. Arcade navegable: todos los minijuegos enlazados.
class TabJuegos extends StatelessWidget {
  const TabJuegos({
    super.key,
    required this.abrirJuego,
    this.completadas = const [],
    this.cobradas = const [],
  });
  final ValueChanged<String> abrirJuego;
  final List<String> completadas;

  final List<String> cobradas;
  String nivel(JuegoNivel juego) =>
      'Nivel ${juego.siguiente(completadas)} de ${ProgressionNiveles.maximo}';

  String premio(JuegoNivel juego) {
    final actual = juego.siguiente(completadas);
    final id = juego.actividad(actual);
    if (completadas.contains(id)) return 'Completado ✓';
    if (ProgressionNiveles.cobrada(id, cobradas)) return 'Premio cobrado';
    return '+${juego.premio(actual)} 💧';
  }

  @override
  Widget build(BuildContext context) => ListView(
    children: [
      const CabeceraAventura(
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
                onTap: () => abrirJuego('clasifica'),
                borderRadius: BorderRadius.circular(26),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'RETO DE HOY',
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
                    premio: premio(JuegoNivel.limpieza),
                    color: AppColors.naturaleza,
                    onTap: () => abrirJuego('limpia'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TarjetaJuego(
                    icono: Icons.check_circle_outline,
                    titulo: 'Mito o verdad',
                    subtitulo: nivel(JuegoNivel.mito),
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
                    premio: premio(JuegoNivel.clasificacion),
                    color: AppColors.naturaleza,
                    onTap: () => abrirJuego('clasifica'),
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
                    premio: premio(JuegoNivel.trivia),
                    color: AppColors.juegos,
                    onTap: () => abrirJuego('niveles'),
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
                        : '+${ProgressionNiveles.premioTriviaClasica} 💧',
                    color: AppColors.fondo,
                    onTap: () => abrirJuego('trivia'),
                  ),
                ),
              ],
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
  });
  final IconData icono;
  final String titulo, subtitulo, premio;
  final Color color;
  final VoidCallback onTap;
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
          ],
        ),
      ),
    ),
  );
}
