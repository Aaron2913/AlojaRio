import 'package:flutter/material.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/features/explorar/presentation/pages/explorar.dart';
import 'package:alojario/features/explorar/presentation/pages/mapa_magico.dart';
import 'package:alojario/features/explorar/presentation/pages/historia_zona_page.dart';
import 'package:alojario/features/explorar/presentation/pages/aventura_pages.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import 'package:alojario/features/jugador/presentation/state/mensaje_actividad.dart';
import 'package:alojario/features/trivia/presentation/pages/trivia.dart';
import 'package:alojario/features/trivia/presentation/pages/trivia_niveles.dart';
import 'package:alojario/features/limpieza/presentation/pages/limpia_rio.dart';
import 'package:alojario/features/minijuegos/presentation/pages/mito_verdad.dart';
import 'package:alojario/features/minijuegos/presentation/pages/memoria_parejas.dart';
import 'package:alojario/features/minijuegos/presentation/pages/sopa_letras.dart';
import 'package:alojario/features/minijuegos/presentation/pages/crucigrama.dart';
import 'package:alojario/features/minijuegos/presentation/pages/clasifica_residuos.dart';
import 'package:alojario/features/premios/presentation/pages/tienda_gotitas.dart';
import 'package:alojario/features/premios/presentation/pages/liga_cristalino.dart';
import 'package:alojario/features/rio_hoy/presentation/pages/rio_hoy.dart';
import 'package:alojario/features/jugador/presentation/pages/perfil_jugador.dart';
import 'package:alojario/features/inicio/presentation/widgets/barra_navegacion.dart';
import 'package:alojario/features/inicio/presentation/widgets/tab_inicio.dart';
import 'package:alojario/features/inicio/presentation/widgets/tab_mapa.dart';
import 'package:alojario/features/inicio/presentation/widgets/tab_juegos.dart';
import 'package:alojario/features/inicio/presentation/widgets/tab_premios.dart';

/// Raíz del flujo después del registro. El botón Atrás no regresa al nombre.
class Inicio extends StatefulWidget {
  const Inicio({
    super.key,
    required this.nombre,
    required this.personaje,
    this.pestanaInicial = 0,
  });
  final String nombre;
  final String personaje;
  final int pestanaInicial;

  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> {
  late int _pestana;
  @override
  void initState() {
    super.initState();
    _pestana = widget.pestanaInicial;
  }

  void _ir(int indice) => setState(() => _pestana = indice);

  Future<void> _abrir(Widget pagina) async {
    await Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => pagina));
  }

  void _jugarLimpieza() => _abrirJuego('limpia');

  Future<void> _jugarTrivia() async {
    final puntos = await Navigator.of(
      context,
    ).push<int>(MaterialPageRoute(builder: (_) => const Trivia()));
    if (!mounted || puntos == null) return;
    try {
      final resultado = await AppDependencies.jugadorController.finalizarTrivia(
        puntos,
      );
      if (!mounted) return;
      _aviso('¡Trivia terminada! ${resultado.mensajePremio}');
    } catch (e) {
      if (mounted) _aviso('No se pudo guardar la trivia. Comprueba Internet.');
    }
  }

  void _aviso(String texto) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto), duration: const Duration(seconds: 3)),
    );
  }

  void _abrirJuego(String id) {
    switch (id) {
      case 'limpia':
        _abrir(
          LimpiaRio(
            nivel: AppDependencies.jugadorController.nivelActual(
              JuegoNivel.limpieza,
            ),
          ),
        );
      case 'trivia':
        _jugarTrivia();
      case 'niveles':
        _abrir(
          TriviaNivelPage(
            nivel: AppDependencies.jugadorController.nivelActual(
              JuegoNivel.trivia,
            ),
          ),
        );
      case 'mito':
        _abrir(
          MitoVerdadPage(
            nivel: AppDependencies.jugadorController.nivelActual(
              JuegoNivel.mito,
            ),
          ),
        );
      case 'memoria':
        _abrir(
          MemoriaParejasPage(
            nivel: AppDependencies.jugadorController.nivelActual(
              JuegoNivel.memoria,
            ),
          ),
        );
      case 'sopa':
        _abrir(const SopaLetrasNivelesPage());
      case 'crucigrama':
        _abrir(
          CrucigramaPage(
            nivel: AppDependencies.jugadorController.nivelActual(
              JuegoNivel.crucigrama,
            ),
          ),
        );
      case 'clasifica':
        _abrir(
          ClasificaResiduosPage(
            nivel: AppDependencies.jugadorController.nivelActual(
              JuegoNivel.clasificacion,
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: AppDependencies.jugadorController,
    builder: (context, _) {
      final jugador = AppDependencies.jugadorController.jugador;
      final nombre = jugador?.nombre ?? widget.nombre;
      final personaje = jugador?.personaje ?? widget.personaje;
      final completada = jugador?.misionCompletada ?? false;
      final mejor = jugador?.mejorPuntaje ?? -1;
      final vistas = <Widget>[
        TabInicio(
          nombre: nombre,
          personaje: personaje,
          completadas: jugador?.actividadesCompletadas ?? 0,
          nivel: jugador?.nivelGuardian ?? 1,
          irMapa: () => _ir(1),
          irJuegos: () => _ir(2),
          irPremios: () => _ir(3),
          jugarMision: _jugarLimpieza,
          irRioHoy: () => _abrir(const RioHoy()),
        ),
        TabMapa(
          abrirMapa: () => _abrir(const MapaMagico()),
          abrirExplorar: () => _abrir(const Explorar()),
          abrirZonas: () => _abrir(const ExploraZonasPage()),
          abrirMisiones: () => _abrir(const MapaMisionesPage()),
          abrirReto: () => _abrir(const RetoDelSectorPage()),
          abrirRio: () => _abrir(const ExploraRioPage()),
          abrirSur: () => _abrir(const HistoriaZonaPage(zonaId: 1)),
          abrirCentro: () => _abrir(const HistoriaZonaPage(zonaId: 2)),
          abrirNorte: () => _abrir(const HistoriaZonaPage(zonaId: 3)),
        ),
        TabJuegos(
          abrirJuego: _abrirJuego,
          completadas: jugador?.retosCompletados ?? const [],
          cobradas: jugador?.recompensasCobradas ?? const [],
        ),
        TabPremios(
          mejorPuntaje: mejor,
          misionCompletada: completada,
          abrirTienda: () => _abrir(const TiendaGotitasPage()),
          abrirLiga: () => _abrir(const LigaCristalinoPage()),
          abrirPerfil: () => _abrir(const PerfilJugadorPage()),
        ),
      ];
      return Scaffold(
        backgroundColor: _pestana == 2 ? AppColors.crema : AppColors.fondo,
        body: SafeArea(
          bottom: false,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 190),
            child: KeyedSubtree(
              key: ValueKey(_pestana),
              child: vistas[_pestana],
            ),
          ),
        ),
        bottomNavigationBar: BarraNavegacion(
          seleccionado: _pestana,
          onSeleccionar: _ir,
        ),
      );
    },
  );
}
