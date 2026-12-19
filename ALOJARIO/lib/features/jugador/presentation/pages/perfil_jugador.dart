import 'package:alojario/features/jugador/presentation/state/jugador_controller.dart';
import 'package:alojario/core/error/app_exception.dart';
import 'package:flutter/material.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import 'package:alojario/core/widgets/personaje_estilo.dart';

class PerfilJugadorPage extends StatefulWidget {
  const PerfilJugadorPage({super.key, this.control});
  final JugadorController? control;

  @override
  State<PerfilJugadorPage> createState() => _PerfilJugadorPageState();
}

class _PerfilJugadorPageState extends State<PerfilJugadorPage> {
  JugadorController get _control =>
      widget.control ?? AppDependencies.jugadorController;
  late String _seleccion;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _seleccion = _control.jugador?.personaje ?? 'Goti';
  }

  Future<void> _actualizar() async {
    if (_guardando) return;
    setState(() => _guardando = true);
    final control = _control;
    try {
      await control.recargar();
      if (!mounted) return;
      _seleccion = control.jugador?.personaje ?? _seleccion;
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

  Future<void> _confirmar() async {
    final anterior = _control.jugador?.personaje;
    if (_guardando || anterior == _seleccion) return;
    setState(() => _guardando = true);
    try {
      await _control.cambiarMascota(_seleccion);
      if (!mounted) return;
      avisoAlojario(context, '¡Tu nuevo compañero ya está contigo!');
    } catch (error) {
      if (!mounted) return;
      setState(() => _seleccion = anterior ?? 'Goti');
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
  Widget build(BuildContext context) {
    final jugador = _control.jugador;
    return AlojarioPage(
      titulo: 'Mi perfil',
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
              child: ListTile(
                key: Key('mascota_$nombre'),
                onTap: _guardando
                    ? null
                    : () => setState(() => _seleccion = nombre),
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
      ],
    );
  }
}
