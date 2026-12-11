import 'package:flutter/material.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'cabecera_aventura.dart';

/// Frame 19. Arcade navegable: todos los minijuegos enlazados.
class TabJuegos extends StatelessWidget {
  const TabJuegos({
    super.key,
    required this.abrirJuego,
    this.completadas = const [],
  });
  final ValueChanged<String> abrirJuego;
  final List<String> completadas;

  int nivel(String juego) {
    for (int i = 1; i <= 5; i++) {
      if (!completadas.contains('${juego}_nivel_$i')) return i;
    }
    return 5;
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
                child: const Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'RETO DE HOY',
                        style: TextStyle(
                          color: AppColors.recompensa,
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        '¡Protege al río!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '+40 GOTITAS · ¡JUEGA YA!',
                        style: TextStyle(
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
                    subtitulo: 'Nivel ${nivel('limpia_rio')} de 5',
                    premio: '+30 💧',
                    color: AppColors.naturaleza,
                    onTap: () => abrirJuego('limpia'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TarjetaJuego(
                    icono: Icons.check_circle_outline,
                    titulo: 'Mito o verdad',
                    subtitulo: 'Nivel ${nivel('mito_verdad')} de 5',
                    premio: '+40 💧',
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
                    subtitulo: 'Nivel ${nivel('memoria')} de 5',
                    premio: '+25 💧',
                    color: const Color(0xFFFDD3C2),
                    onTap: () => abrirJuego('memoria'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TarjetaJuego(
                    icono: Icons.text_fields,
                    titulo: 'Sopa de letras',
                    subtitulo: 'Busca pistas',
                    premio: '+20 💧',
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
                    subtitulo: 'Nivel ${nivel('crucigrama')} de 5',
                    premio: '+30 💧',
                    color: AppColors.recompensa,
                    onTap: () => abrirJuego('crucigrama'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TarjetaJuego(
                    icono: Icons.recycling,
                    titulo: 'Clasifica residuos',
                    subtitulo: 'Nivel ${nivel('clasifica')} de 5',
                    premio: '+40 💧',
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
                    subtitulo: 'Nivel ${nivel('trivia')} de 5',
                    premio: '+30 💧',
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
                    premio: '+30 💧',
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
