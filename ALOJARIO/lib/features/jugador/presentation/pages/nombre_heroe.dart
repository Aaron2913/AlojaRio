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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Elige un apodo de 1 a 24 caracteres.')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ElegirPersonaje(nombre: nuevoNombre)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.crema,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SizedBox(
              height: constraints.maxHeight < 770 ? 770 : constraints.maxHeight,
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
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: AppColors.azulOscuro,
                              size: 20,
                            ),
                            tooltip: 'Regresar',
                          ),
                          const Spacer(),
                          _paso('PASO 1 DE 2'),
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
                        onChanged: (texto) => setState(() => nombre = texto),
                        style: const TextStyle(
                          color: AppColors.texto,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: InputDecoration(
                          counterText: '',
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
                              color: AppColors.azulRio,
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
                      Row(
                        children: [
                          Expanded(
                            child: _chipSugerencia(
                              '⚡ SÚPER MATEO',
                              AppColors.recompensa,
                              () => _sugerir('Súper Mateo'),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: _chipSugerencia(
                              '💧 VALEN RÍO',
                              AppColors.naturaleza,
                              () => _sugerir('Valen Río'),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      const SizedBox(height: 34),
                      SizedBox(
                        width: double.infinity,
                        height: 58,
                        child: ElevatedButton(
                          key: const Key('siguiente_nombre'),
                          onPressed: _continuar,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.azulRio,
                            foregroundColor: Colors.white,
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
          child: SizedBox(
            height: 50,
            child: Center(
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
