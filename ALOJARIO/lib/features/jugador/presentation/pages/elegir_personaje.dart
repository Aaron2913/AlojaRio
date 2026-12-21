import 'package:alojario/core/navigation/navegacion.dart';
import 'package:alojario/core/navigation/salida_protegida.dart';
import 'package:alojario/core/error/app_exception.dart';
import 'package:flutter/material.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/features/inicio/presentation/pages/inicio.dart';

/// Diseño 03. La selección es un estado local controlado con setState.
class ElegirPersonaje extends StatefulWidget {
  const ElegirPersonaje({super.key, required this.nombre});
  final String nombre;

  @override
  State<ElegirPersonaje> createState() => _ElegirPersonajeState();
}

class _ElegirPersonajeState extends State<ElegirPersonaje> {
  String personaje = 'Goti';
  bool _confirmando = false;

  static const personajes = <String, String>{
    'Goti': 'assets/imagenes/goti.png',
    'Tuga': 'assets/imagenes/tuga.png',
    'Coli': 'assets/imagenes/coli.png',
  };

  static const fondos = <String, Color>{
    'Goti': Color(0xFFE7F7FF),
    'Tuga': Color(0xFFC6F0D8),
    'Coli': Color(0xFFE4D7FF),
  };

  void _elegir(String opcion) {
    if (!_confirmando) setState(() => personaje = opcion);
  }

  Future<void> _confirmar() async {
    if (_confirmando || !rutaActiva(context)) return;
    setState(() => _confirmando = true);
    try {
      await AppDependencies.jugadorController.seleccionar(
        nombre: widget.nombre,
        personaje: personaje,
      );
      if (!mounted) return;
      // Confirma en Supabase ANTES de quitar el registro del historial.
      establecerRaiz(
        context,
        Inicio(nombre: widget.nombre, personaje: personaje),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppException.mensaje(
              e,
              'No se pudo guardar el perfil. Inténtalo de nuevo.',
            ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _confirmando = false);
    }
  }

  @override
  Widget build(BuildContext context) => SalidaProtegida(
    guardando: _confirmando,
    aviso: personaje == 'Goti'
        ? null
        : 'Volverás a elegir compañero. Tu apodo seguirá escrito.',
    child: _formulario(context),
  );

  Widget _formulario(BuildContext context) {
    final otros = personajes.keys
        .where((nombre) => nombre != personaje)
        .toList();
    return Scaffold(
      backgroundColor: AppColors.crema,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    right: -100,
                    top: -95,
                    child: Container(
                      width: 218,
                      height: 218,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFFD6F5F7),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          IconButton(
                            onPressed: _confirmando
                                ? null
                                : () => Navigator.maybePop(context),
                            tooltip: 'Regresar',
                            icon: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: AppColors.azulOscuro,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 19,
                                  vertical: 11,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(22),
                                ),
                                child: const Text(
                                  'PASO 2 DE 2',
                                  style: TextStyle(
                                    color: AppColors.azulOscuro,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      const Text(
                        '¡Elige tu\ncompañero!',
                        style: TextStyle(
                          fontSize: 37,
                          height: 1.07,
                          color: AppColors.texto,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        '¿Quién te acompañará a salvar el río?',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.azulOscuro,
                        ),
                      ),
                      const SizedBox(height: 29),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        child: _tarjetaPrincipal(personaje),
                      ),
                      const SizedBox(height: 17),
                      Row(
                        children: [
                          Expanded(child: _tarjetaPequena(otros[0])),
                          const SizedBox(width: 12),
                          Expanded(child: _tarjetaPequena(otros[1])),
                        ],
                      ),
                      const SizedBox(height: 19),
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE2FBF2),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: const Text(
                            '✓ PUEDES CAMBIARLO DESPUÉS',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: AppColors.azulOscuro,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          key: const Key('confirmar_companero'),
                          onPressed: _confirmando ? null : _confirmar,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(48, 56),
                            backgroundColor: AppColors.azulRio,
                            foregroundColor: AppColors.texto,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(23),
                            ),
                          ),
                          child: Text(
                            _confirmando
                                ? 'Guardando…'
                                : '¡VAMOS, ${personaje.toUpperCase()}!',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tarjetaPrincipal(String nombre) => Material(
    key: ValueKey('tarjeta_seleccionada_$nombre'),
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(26),
      side: const BorderSide(color: AppColors.azulRio, width: 3),
    ),
    child: Container(
      constraints: const BoxConstraints(minHeight: 200),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: MediaQuery.sizeOf(context).width < 400 ? 92 : 132,
            height: 132,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: fondos[nombre],
              shape: BoxShape.circle,
            ),
            child: Image.asset(
              personajes[nombre]!,
              height: 119,
              width: 119,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    nombre.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 29,
                      color: AppColors.azulOscuro,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.recompensa,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'MI FAVORITO ★',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.texto,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 13),
                const Text(
                  '¡Vamos juntos!',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.azulOscuro,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _tarjetaPequena(String nombre) => Material(
    key: Key('seleccionar_$nombre'),
    color: Colors.white,
    borderRadius: BorderRadius.circular(23),
    child: InkWell(
      onTap: () => _elegir(nombre),
      borderRadius: BorderRadius.circular(23),
      child: Container(
        constraints: const BoxConstraints(minHeight: 158),
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 95,
              height: 95,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: fondos[nombre],
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                personajes[nombre]!,
                width: 78,
                height: 78,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              nombre.toUpperCase(),
              style: const TextStyle(
                fontSize: 18,
                color: AppColors.texto,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
