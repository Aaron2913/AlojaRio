import 'package:flutter/material.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/features/explorar/presentation/pages/explorar.dart';
import 'package:alojario/features/explorar/presentation/pages/mapa_magico.dart';
import 'package:alojario/features/explorar/presentation/pages/historia_zona_page.dart';
import 'package:alojario/features/explorar/presentation/pages/aventura_pages.dart';
import 'package:alojario/features/retos/presentation/pages/retos_sector.dart';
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

  Future<void> _abrirMapa() async {
    final completada = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const MapaMagico()));
    if (!mounted) return;
    if (completada == true) await _registrarMision();
  }

  Future<void> _abrirExplorar() async {
    final completada = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const Explorar()));
    if (!mounted) return;
    if (completada == true) await _registrarMision();
  }

  Future<void> _jugarLimpieza() async {
    final completada = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const LimpiaRio()));
    if (!mounted) return;
    if (completada == true) await _registrarMision();
  }

  Future<void> _registrarMision() async {
    try {
      final nueva = await AppDependencies.jugadorController.completarMision();
      if (!mounted) return;
      _aviso(
        nueva
            ? '¡Misión completada! +30 gotitas 💧'
            : '¡Misión completada! Ya cobraste esta recompensa.',
      );
    } catch (e) {
      if (mounted) _aviso('No se pudo guardar la misión. Comprueba Internet.');
    }
  }

  Future<void> _jugarTrivia() async {
    final puntos = await Navigator.of(
      context,
    ).push<int>(MaterialPageRoute(builder: (_) => const Trivia()));
    if (!mounted || puntos == null) return;
    try {
      final nueva = await AppDependencies.jugadorController.registrarTrivia(
        puntos,
      );
      if (!mounted) return;
      _aviso(
        nueva
            ? '¡Trivia terminada! +30 gotitas 💧'
            : 'Resultado registrado. Esta trivia ya entregó sus gotitas.',
      );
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
            nivel: AppDependencies.jugadorController.nivelActual('limpia_rio'),
          ),
        );
      case 'trivia':
        _jugarTrivia();
      case 'niveles':
        _abrir(
          TriviaNivelPage(
            nivel: AppDependencies.jugadorController.nivelActual('trivia'),
          ),
        );
      case 'mito':
        _abrir(
          MitoVerdadPage(
            nivel: AppDependencies.jugadorController.nivelActual('mito_verdad'),
          ),
        );
      case 'memoria':
        _abrir(
          MemoriaParejasPage(
            nivel: AppDependencies.jugadorController.nivelActual('memoria'),
          ),
        );
      case 'sopa':
        _abrir(const SopaLetrasNivelesPage());
      case 'crucigrama':
        _abrir(
          CrucigramaPage(
            nivel: AppDependencies.jugadorController.nivelActual('crucigrama'),
          ),
        );
      case 'clasifica':
        _abrir(
          ClasificaResiduosPage(
            nivel: AppDependencies.jugadorController.nivelActual('clasifica'),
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
          triviaCompletada: mejor >= 0,
          misionCompletada: completada,
          totalRetosCompletados: jugador?.retosCompletados.length ?? 0,
          irMapa: () => _ir(1),
          irJuegos: () => _ir(2),
          irPremios: () => _ir(3),
          jugarMision: _jugarLimpieza,
          irRioHoy: () => _abrir(const RioHoy()),
        ),
        TabMapa(
          abrirMapa: _abrirMapa,
          abrirExplorar: _abrirExplorar,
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
