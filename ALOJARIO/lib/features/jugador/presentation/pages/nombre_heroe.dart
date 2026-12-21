import 'package:alojario/core/navigation/navegacion.dart';
import 'package:alojario/core/navigation/salida_protegida.dart';
import 'package:alojario/features/jugador/domain/usecases/guardar_jugador.dart';
import 'package:flutter/material.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/features/jugador/presentation/pages/elegir_personaje.dart';

/// Diseño 02 de Figma: aquí se practica StatefulWidget, setState y Navigator.
class NombreHeroe extends StatefulWidget {
  const NombreHeroe({super.key});

  @override
  State<NombreHeroe> createState() => _NombreHeroeState();
}

class _NombreHeroeState extends State<NombreHeroe> {
  final TextEditingController _nombreController = TextEditingController();
  String nombre = '';
  bool _mostrarError = false;

  @override
  void dispose() {
    _nombreController.dispose();
    super.dispose();
  }

  void _sugerir(String sugerencia) {
    _nombreController.text = sugerencia;
    _nombreController.selection = TextSelection.collapsed(
      offset: sugerencia.length,
    );
    setState(() => nombre = sugerencia);
  }

  void _continuar() {
    final nuevoNombre = _nombreController.text.trim();
    if (!GuardarJugador.apodoValido(nuevoNombre)) {
      setState(() => _mostrarError = true);
      return;
    }
    FocusScope.of(context).unfocus();
    abrirPagina<void>(context, ElegirPersonaje(nombre: nuevoNombre));
  }

  @override
  Widget build(BuildContext context) => SalidaProtegida(
    aviso: nombre.trim().isEmpty
        ? null
        : 'Si vuelves a la bienvenida, se perderá el apodo que escribiste.',
    child: _formulario(context),
  );

  Widget _formulario(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.crema,
      resizeToAvoidBottomInset: true,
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
                    right: -90,
                    top: -80,
                    child: Container(
                      width: 205,
                      height: 205,
                      decoration: const BoxDecoration(
                        color: Color(0xFFD6F5F7),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 13),
                      Row(
                        children: [
                          IconButton(
                            key: const Key('regresar_desde_nombre'),
                            onPressed: () => Navigator.maybePop(context),
                            icon: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: AppColors.azulOscuro,
                              size: 20,
                            ),
                            tooltip: 'Regresar',
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: _paso('PASO 1 DE 2'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        '¿Cómo te llamas?',
                        style: TextStyle(
                          fontSize: 32,
                          height: 1.08,
                          fontWeight: FontWeight.w900,
                          color: AppColors.texto,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        '¡Los héroes también tienen apodos!',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.azulOscuro,
                        ),
                      ),
                      const SizedBox(height: 29),
                      Center(
                        child: Container(
                          width: 168,
                          height: 168,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE7F7FF),
                            shape: BoxShape.circle,
                          ),
                          child: Image.asset(
                            'assets/imagenes/goti.png',
                            height: 133,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 18,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(27),
                        ),
                        child: const Column(
                          children: [
                            Text(
                              '¡Qué emoción conocerte!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w900,
                                color: AppColors.texto,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Escribe tu nombre de explorador',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.azulOscuro,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 25),
                      TextField(
                        key: const Key('campo_nombre_heroe'),
                        controller: _nombreController,
                        maxLength: GuardarJugador.maximo,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _continuar(),
                        scrollPadding: const EdgeInsets.only(bottom: 80),
                        onChanged: (texto) => setState(() => nombre = texto),
                        style: const TextStyle(
                          color: AppColors.texto,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Apodo',
                          errorText:
                              _mostrarError &&
                                  !GuardarJugador.apodoValido(nombre.trim())
                              ? 'Elige un apodo de 1 a 24 caracteres.'
                              : null,
                          hintText: 'Tu apodo...',
                          hintStyle: const TextStyle(
                            color: AppColors.azulOscuro,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                          prefixIcon: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: CircleAvatar(
                              radius: 18,
                              backgroundColor: Colors.white,
                              child: Icon(
                                Icons.sentiment_satisfied_alt_outlined,
                                color: AppColors.azulOscuro,
                                size: 22,
                              ),
                            ),
                          ),
                          prefixIconConstraints: const BoxConstraints(
                            minWidth: 64,
                          ),
                          filled: true,
                          fillColor: AppColors.fondo,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 23,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(21),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(21),
                            borderSide: const BorderSide(
                              color: AppColors.azulOscuro,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 25),
                      const Center(
                        child: Text(
                          '¿NECESITAS UNA IDEA?',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.azulOscuro,
                          ),
                        ),
                      ),
                      const SizedBox(height: 13),
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 12,
                          runSpacing: 10,
                          children: [
                            _chipSugerencia(
                              '⚡ SÚPER MATEO',
                              AppColors.recompensa,
                              () => _sugerir('Súper Mateo'),
                            ),
                            _chipSugerencia(
                              '💧 VALEN RÍO',
                              AppColors.naturaleza,
                              () => _sugerir('Valen Río'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          key: const Key('siguiente_nombre'),
                          onPressed: _continuar,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(48, 56),
                            backgroundColor: AppColors.azulRio,
                            foregroundColor: AppColors.texto,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(23),
                            ),
                          ),
                          child: const Text(
                            '¡SIGUIENTE!',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 25),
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

  Widget _paso(String texto) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(25),
    ),
    child: Text(
      texto,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w900,
        color: AppColors.azulOscuro,
      ),
    ),
  );

  Widget _chipSugerencia(String texto, Color color, VoidCallback accion) =>
      Material(
        color: color,
        borderRadius: BorderRadius.circular(26),
        child: InkWell(
          onTap: accion,
          borderRadius: BorderRadius.circular(26),
          child: Container(
            constraints: const BoxConstraints(minHeight: 50),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: Center(
              widthFactor: 1,
              child: Text(
                texto,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.texto,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
      );
}
