import 'package:alojario/features/sauces_norte/presentation/pages/guardianes_sauces_norte.dart';
import 'package:alojario/features/jugador/presentation/state/jugador_controller.dart';
import 'package:alojario/core/error/app_exception.dart';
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
    this.control,
  });
  final String nombre;
  final String personaje;
  final int pestanaInicial;
  final JugadorController? control;

  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> {
  JugadorController get _control =>
      widget.control ?? AppDependencies.jugadorController;
  late int _pestana;
  int? _triviaPendiente;
  bool _guardandoTrivia = false;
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

  void _jugarLimpieza() => _abrirJuego('limpieza');

  Future<void> _jugarTrivia() async {
    if (_triviaPendiente != null) return _guardarTrivia();
    final puntos = await Navigator.of(
      context,
    ).push<int>(MaterialPageRoute(builder: (_) => const Trivia()));
    if (!mounted || puntos == null) return;
    _triviaPendiente = puntos;
    await _guardarTrivia();
  }

  Future<void> _guardarTrivia() async {
    final puntos = _triviaPendiente;
    if (puntos == null || _guardandoTrivia) return;
    setState(() => _guardandoTrivia = true);
    try {
      final resultado = await _control.finalizarTrivia(puntos);
      if (!mounted) return;
      _triviaPendiente = null;
      _aviso('¡Trivia terminada! ${resultado.mensajePremio}');
    } catch (e) {
      if (mounted) {
        _aviso(
          AppException.mensaje(
            e,
            'No se pudo confirmar la trivia. Puedes volver a intentarlo.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _guardandoTrivia = false);
    }
  }

  void _aviso(String texto) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto), duration: const Duration(seconds: 3)),
    );
  }

  void _abrirJuego(String id) {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    switch (id) {
      case 'clasica':
        _jugarTrivia();
      case 'sopa':
        _abrir(const SopaLetrasNivelesPage());
      case 'sauces':
        _abrir(const GuardianesSaucesNortePage());
      default:
        final juego = JuegoNivel.values.byName(id);
        _abrirNivel(juego, _control.nivelActual(juego));
    }
  }

  void _abrirNivel(JuegoNivel juego, int nivel) {
    if (!_control.desbloqueado(juego, nivel)) return;
    _abrir(switch (juego) {
      JuegoNivel.limpieza => LimpiaRio(nivel: nivel),
      JuegoNivel.mito => MitoVerdadPage(nivel: nivel),
      JuegoNivel.memoria => MemoriaParejasPage(nivel: nivel),
      JuegoNivel.crucigrama => CrucigramaPage(nivel: nivel),
      JuegoNivel.clasificacion => ClasificaResiduosPage(nivel: nivel),
      JuegoNivel.trivia => TriviaNivelPage(nivel: nivel),
      JuegoNivel.sopa => SopaLetrasPage(nivel: nivel),
      JuegoNivel.sauces => const GuardianesSaucesNortePage(),
    });
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _control,
    builder: (context, _) {
      final control = _control;
      final jugador = control.jugador;
      final error = control.errorSincronizacion;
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
          abrirNivel: _abrirNivel,
          completadas: jugador?.retosCompletados ?? const [],
          cobradas: jugador?.recompensasCobradas ?? const [],
        ),
        TabPremios(
          mejorPuntaje: mejor,
          misionCompletada: completada,
          abrirTienda: () => _abrir(const TiendaGotitasPage()),
          abrirLiga: () => _abrir(const LigaCristalinoPage()),
          abrirPerfil: () => _abrir(PerfilJugadorPage(control: _control)),
        ),
      ];
      return Scaffold(
        backgroundColor: _pestana == 2 ? AppColors.crema : AppColors.fondo,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              if (_triviaPendiente != null || error != null)
                Material(
                  color: AppColors.crema,
                  child: ListTile(
                    title: Text(
                      _triviaPendiente != null
                          ? 'Trivia pendiente de confirmar'
                          : 'Comprueba tu progreso',
                    ),
                    subtitle: error == null ? null : Text(error.message),
                    trailing: control.ocupado || _guardandoTrivia
                        ? const SizedBox.square(
                            dimension: 24,
                            child: CircularProgressIndicator(),
                          )
                        : IconButton(
                            tooltip: 'Reintentar',
                            icon: const Icon(Icons.refresh),
                            onPressed: () async {
                              if (_triviaPendiente != null) {
                                return _guardarTrivia();
                              }
                              try {
                                await control.recargar();
                              } catch (e) {
                                if (mounted) {
                                  _aviso(
                                    AppException.mensaje(
                                      e,
                                      'No se pudo actualizar tu perfil.',
                                    ),
                                  );
                                }
                              }
                            },
                          ),
                  ),
                ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 190),
                  child: KeyedSubtree(
                    key: ValueKey(_pestana),
                    child: vistas[_pestana],
                  ),
                ),
              ),
            ],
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
