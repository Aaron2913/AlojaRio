import 'package:alojario/core/navigation/navegacion.dart';
import 'package:alojario/core/navigation/salida_protegida.dart';
import 'package:alojario/features/jugador/presentation/state/jugador_controller.dart';
import 'package:alojario/core/error/app_exception.dart';
import 'package:flutter/material.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import 'package:alojario/core/widgets/personaje_estilo.dart';
import '../../domain/usecases/guardar_jugador.dart';
import 'partidas_pendientes.dart';
import 'package:alojario/features/onboarding/presentation/pages/acceso_juego.dart';

class PerfilJugadorPage extends StatefulWidget {
  const PerfilJugadorPage({super.key, this.control});
  final JugadorController? control;

  @override
  State<PerfilJugadorPage> createState() => _PerfilJugadorPageState();
}

class _PerfilJugadorPageState extends State<PerfilJugadorPage> {
  JugadorController get _control =>
      widget.control ?? AppDependencies.jugadorController;
  String? _borrador;
  String get _seleccion => _borrador ?? _control.jugador?.personaje ?? 'Goti';
  String? get _avisoSalida => _control.jugador?.personaje == _seleccion
      ? null
      : 'Todavía no confirmaste a $_seleccion como compañero.';
  bool _guardando = false;

  Future<void> _actualizar() async {
    if (_guardando) return;
    if (!await SalidaProtegida.confirmar(context, _avisoSalida) ||
        !mounted ||
        _guardando) {
      return;
    }
    setState(() => _guardando = true);
    final control = _control;
    try {
      await control.recargar();
      if (!mounted) return;
      if (control.jugador == null) throw AppException.sesion;
      _borrador = null;
      avisoAlojario(context, 'Tu perfil está actualizado.');
    } catch (error) {
      if (mounted) {
        avisoAlojario(
          context,
          AppException.mensaje(error, 'No se pudo actualizar tu perfil.'),
        );
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _editarApodo() async {
    final perfil = _control.jugador;
    if (_guardando || perfil == null || !rutaActiva(context)) return;
    final guardado = await showDialog<bool>(
      barrierDismissible: false,
      context: context,
      builder: (_) => _EditarApodo(control: _control, anterior: perfil.nombre),
    );
    if (!mounted || guardado != true) return;
    avisoAlojario(context, 'Tu apodo se actualizó.');
  }

  Future<void> _confirmar() async {
    final anterior = _control.jugador?.personaje;
    if (_guardando || anterior == _seleccion) return;
    setState(() => _guardando = true);
    try {
      await _control.cambiarMascota(_seleccion);
      if (!mounted) return;
      _borrador = null;
      avisoAlojario(context, '¡Tu nuevo compañero ya está contigo!');
    } catch (error) {
      if (!mounted) return;
      avisoAlojario(
        context,
        AppException.mensaje(
          error,
          'No se pudo guardar el cambio. Inténtalo de nuevo.',
        ),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _control,
    builder: (context, _) => _contenido(context),
  );

  Widget _contenido(BuildContext context) {
    final jugador = _control.jugador;
    return AlojarioPage(
      titulo: 'Mi perfil',
      avisoSalida: _avisoSalida,
      guardando: _guardando,
      subtitulo: jugador?.nombre ?? 'Guardián del agua',
      pestanaActiva: 3,
      children: [
        ListTile(
          leading: Icon(
            _control.conectadoANube
                ? Icons.cloud_outlined
                : Icons.phone_android,
          ),
          title: Text(_control.conectadoANube ? 'Supabase' : 'DEMO local'),
          subtitle: Text(
            _control.conectadoANube
                ? 'Progreso de tu sesión'
                : 'Guardado solo en este dispositivo',
          ),
          trailing: IconButton(
            tooltip: 'Actualizar perfil',
            onPressed: _guardando ? null : _actualizar,
            icon: const Icon(Icons.refresh),
          ),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            TextButton.icon(
              onPressed: _guardando || jugador == null ? null : _editarApodo,
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Editar apodo'),
            ),
          ],
        ),
        ListTile(
          leading: const Icon(Icons.sports_esports_outlined),
          title: const Text('Partidas pendientes'),
          trailing: const Icon(Icons.chevron_right),
          onTap: _guardando || jugador == null
              ? null
              : () async {
                  await abrirPagina<void>(
                    context,
                    PartidasPendientesPage(control: _control),
                  );
                },
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: PersonajeEstilo(
            key: ValueKey(_seleccion),
            personaje: _seleccion,
            ancho: 150,
            alto: 175,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'CAMBIAR MI COMPAÑERO',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 18,
            color: AppColors.texto,
          ),
        ),
        const SizedBox(height: 12),
        for (final nombre in const ['Goti', 'Tuga', 'Coli'])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: _seleccion == nombre
                      ? AppColors.azulRio
                      : Colors.transparent,
                  width: 3,
                ),
              ),
              child: Material(
                type: MaterialType.transparency,
                borderRadius: BorderRadius.circular(19),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  key: Key('mascota_$nombre'),
                  onTap: _guardando
                      ? null
                      : () => setState(
                          () => _borrador = jugador?.personaje == nombre
                              ? null
                              : nombre,
                        ),
                  leading: PersonajeEstilo(
                    personaje: nombre,
                    ancho: 48,
                    alto: 55,
                  ),
                  title: Text(
                    nombre,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  trailing: Icon(
                    _seleccion == nombre
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                    color: AppColors.azulOscuro,
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),
        BotonAlojario(
          texto: _guardando ? 'GUARDANDO…' : 'CONFIRMAR COMPAÑERO',
          icono: Icons.pets_rounded,
          onPressed: _guardando || jugador?.personaje == _seleccion
              ? null
              : _confirmar,
        ),
        const SizedBox(height: 12),
        const Text(
          'Tus gotitas, accesorios, medallas y niveles no cambian.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.azulOscuro),
        ),
        if (_control.conectadoANube) ...[
          const Divider(height: 36),
          const Text(
            'Sesión de invitado · Para conservar tu progreso, mantén la sesión abierta.',
            textAlign: TextAlign.center,
          ),
          TextButton.icon(
            icon: const Icon(Icons.logout),
            onPressed: _guardando || _control.ocupado
                ? null
                : () async {
                    if (await SalidaProtegida.confirmar(
                          context,
                          _avisoSalida,
                        ) &&
                        context.mounted) {
                      await confirmarSalida(context, AppDependencies.sesion);
                    }
                  },
            label: const Text('Cerrar sesión'),
          ),
        ],
      ],
    );
  }
}

class _EditarApodo extends StatefulWidget {
  const _EditarApodo({required this.control, required this.anterior});
  final JugadorController control;
  final String anterior;
  @override
  State<_EditarApodo> createState() => _EditarApodoState();
}

class _EditarApodoState extends State<_EditarApodo> {
  late String _nombre = widget.anterior;
  bool _guardando = false;
  String? _error;

  Future<void> _guardar() async {
    if (_guardando ||
        _nombre.trim() == widget.anterior ||
        !GuardarJugador.apodoValido(_nombre)) {
      return;
    }
    setState(() => _guardando = true);
    try {
      if (widget.control.jugador?.nombre != widget.anterior) {
        throw AppException.cambioPendiente;
      }
      await widget.control.cambiarApodo(_nombre);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _guardando = false;
          _error = AppException.mensaje(
            e,
            'No pudimos confirmar el cambio. Inténtalo de nuevo.',
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final valido = GuardarJugador.apodoValido(_nombre);
    return SalidaProtegida(
      guardando: _guardando,
      aviso: _nombre.trim() == widget.anterior
          ? null
          : 'Tu nuevo apodo aún no se ha guardado.',
      child: AlertDialog(
        title: const Text('Editar apodo'),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const Key('nuevo_apodo'),
              initialValue: widget.anterior,
              enabled: !_guardando,
              autofocus: true,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: 'Apodo',
                helperText: 'Usa un apodo de hasta 24 caracteres.',
                helperMaxLines: 2,
                errorText: valido
                    ? null
                    : 'Escribe un apodo válido de 1 a 24 caracteres.',
                errorMaxLines: 3,
              ),
              onChanged: (valor) => setState(() {
                _nombre = valor;
                _error = null;
              }),
              onFieldSubmitted: (_) => _guardar(),
            ),
            if (_error != null)
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _guardando
                ? null
                : () => Navigator.maybePop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed:
                !valido || _guardando || _nombre.trim() == widget.anterior
                ? null
                : _guardar,
            child: Text(_guardando ? 'Guardando…' : 'Guardar'),
          ),
        ],
      ),
    );
  }
}
