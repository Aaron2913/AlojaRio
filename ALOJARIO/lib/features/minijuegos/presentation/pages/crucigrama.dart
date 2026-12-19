import 'package:alojario/features/minijuegos/presentation/widgets/partida.dart';
import 'package:alojario/features/jugador/presentation/state/mensaje_actividad.dart';
import 'package:flutter/material.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';

/// Cada palabra se comprueba individualmente. Las intersecciones se mantienen.
class CrucigramaPage extends StatefulWidget {
  const CrucigramaPage({super.key, this.nivel = 1});
  final int nivel;
  @override
  State<CrucigramaPage> createState() => _CrucigramaPageState();
}

class _Palabra {
  const _Palabra(
    this.texto,
    this.pista,
    this.fila,
    this.columna,
    this.horizontal,
    this.color,
  );
  final String texto, pista;
  final int fila, columna;
  final bool horizontal;
  final Color color;
}

class _CrucigramaPageState extends State<CrucigramaPage>
    with PartidaConAvance<CrucigramaPage> {
  late final List<_Palabra> _palabras;
  static const _niveles = <int, List<_Palabra>>{
    1: [
      _Palabra(
        'RIO',
        '1. Por aquí corre el agua',
        1,
        1,
        true,
        Color(0xFF91DFF5),
      ),
      _Palabra('AGUA', '2. Líquido que da vida', 3, 0, true, Color(0xFFFFDF8E)),
      _Palabra('LOJA', '3. Nuestra ciudad', 0, 3, false, Color(0xFFB9EFCB)),
    ],
    2: [
      _Palabra('RIO', '1. Cauce que da vida', 0, 1, false, Color(0xFF91DFF5)),
      _Palabra(
        'ARBOLES',
        '2. Protegen las orillas',
        0,
        0,
        true,
        Color(0xFFB9EFCB),
      ),
      _Palabra(
        'CONSERVA',
        '3. Acción de cuidar',
        2,
        0,
        true,
        Color(0xFFFFDF8E),
      ),
      _Palabra('AGUA', '4. Recurso esencial', 2, 7, false, Color(0xFFCDEAFE)),
    ],
    3: [
      _Palabra(
        'CUENCA',
        '1. Zona que recoge agua',
        0,
        5,
        false,
        Color(0xFF91DFF5),
      ),
      _Palabra('RIBERA', '2. Borde del río', 2, 2, false, Color(0xFFB9EFCB)),
      _Palabra('LOJA', '3. Ciudad de los ríos', 2, 0, false, Color(0xFFFFDF8E)),
      _Palabra('PECES', '4. Animales acuáticos', 0, 3, true, Color(0xFFCDEAFE)),
      _Palabra(
        'OXIGENO',
        '5. Lo producen las plantas',
        3,
        0,
        true,
        Color(0xFFD6C8FF),
      ),
    ],
    4: [
      _Palabra(
        'BIODIVERSIDAD',
        '1. Variedad de seres vivos',
        2,
        0,
        true,
        Color(0xFF91DFF5),
      ),
      _Palabra(
        'CUENCA',
        '2. Territorio drenado por ríos',
        0,
        6,
        false,
        Color(0xFFB9EFCB),
      ),
      _Palabra(
        'CONTAMINA',
        '3. Introduce sustancias dañinas',
        5,
        2,
        true,
        Color(0xFFFFDF8E),
      ),
      _Palabra(
        'RECICLAJE',
        '4. Recupera materiales',
        0,
        4,
        true,
        Color(0xFFCDEAFE),
      ),
      _Palabra('RIBERA', '5. Orilla protegida', 0, 0, false, Color(0xFFD6C8FF)),
      _Palabra(
        'LOJA',
        '6. Provincia ecuatoriana',
        4,
        3,
        false,
        Color(0xFFFDD3C2),
      ),
    ],
    5: [
      _Palabra(
        'CONSERVACION',
        '1. Acción de proteger la naturaleza',
        1,
        1,
        false,
        Color(0xFF91DFF5),
      ),
      _Palabra(
        'BIODIVERSIDAD',
        '2. Vida diversa en un ecosistema',
        10,
        0,
        true,
        Color(0xFFB9EFCB),
      ),
      _Palabra(
        'CONTAMINACION',
        '3. Presencia de agentes dañinos',
        0,
        9,
        false,
        Color(0xFFFFDF8E),
      ),
      _Palabra(
        'CUENCAS',
        '4. Conjunto de ríos y quebradas',
        0,
        5,
        true,
        Color(0xFFCDEAFE),
      ),
      _Palabra(
        'RIBERAS',
        '5. Tierras junto al cauce',
        0,
        3,
        false,
        Color(0xFFD6C8FF),
      ),
      _Palabra(
        'MALACATOS',
        '6. Río emblemático de Loja',
        8,
        4,
        true,
        Color(0xFFFDD3C2),
      ),
      _Palabra(
        'SOSTENIBLE',
        '7. Satisfacción responsable del presente',
        6,
        3,
        true,
        Color(0xFFC5F6DE),
      ),
      _Palabra(
        'RECICLAJE',
        '8. Nuevo uso de materiales',
        4,
        3,
        true,
        Color(0xFFFFE49F),
      ),
    ],
  };
  final _respuesta = TextEditingController();
  final _encontradas = <int>{};
  int _seleccionada = 0;
  bool _guardando = false;
  bool _terminado = false;
  String _mensaje = 'Toca una casilla o una pista para escribir la palabra.';

  @override
  void initState() {
    super.initState();
    _palabras = _niveles[widget.nivel.clamp(1, 5)]!;
    iniciarAvance(JuegoNivel.crucigrama, widget.nivel, (estado) {
      final palabras = estado['palabras'];
      if (palabras is! List) return;
      for (final (i, p) in _palabras.indexed) {
        if (palabras.contains(p.texto)) _encontradas.add(i);
      }
      _seleccionada = _palabras.indexWhere((p) => !palabras.contains(p.texto));
      if (_seleccionada < 0) _seleccionada = 0;
    });
  }

  @override
  void dispose() {
    _respuesta.dispose();
    super.dispose();
  }

  List<int> _palabrasEn(int fila, int col) => [
    for (int i = 0; i < _palabras.length; i++)
      if (List.generate(
        _palabras[i].texto.length,
        (j) => (
          _palabras[i].fila + (_palabras[i].horizontal ? 0 : j),
          _palabras[i].columna + (_palabras[i].horizontal ? j : 0),
        ),
      ).contains((fila, col)))
        i,
  ];

  void _seleccionar(int indice) {
    if (_guardando || _terminado) return;
    setState(() {
      _seleccionada = indice;
      _mensaje = _encontradas.contains(indice)
          ? '¡Esa palabra ya está completa! Toca otra.'
          : _palabras[indice].pista;
    });
    _respuesta.text = _encontradas.contains(indice)
        ? _palabras[indice].texto
        : '';
  }

  void _tocarCelda(int fila, int col) {
    final disponibles = _palabrasEn(fila, col);
    if (disponibles.isEmpty) return;
    final siguiente =
        disponibles.length > 1 && disponibles.contains(_seleccionada)
        ? disponibles[(disponibles.indexOf(_seleccionada) + 1) %
              disponibles.length]
        : disponibles.firstWhere(
            (i) => !_encontradas.contains(i),
            orElse: () => disponibles.first,
          );
    _seleccionar(siguiente);
  }

  Future<void> _comprobar() async {
    if (_guardando || _terminado || _encontradas.contains(_seleccionada)) {
      return;
    }
    final texto = _respuesta.text
        .trim()
        .toUpperCase()
        .replaceAll("Í", "I")
        .replaceAll("Á", "A")
        .replaceAll("Ó", "O")
        .replaceAll("É", "E")
        .replaceAll("Ú", "U");
    if (texto != _palabras[_seleccionada].texto) {
      setState(() => _mensaje = '¡Casi! Revisa la pista e inténtalo otra vez.');
      return;
    }
    setState(() {
      _encontradas.add(_seleccionada);
      _mensaje = '¡Palabra encontrada! ✨';
    });
    guardarPaso({
      'palabras': _encontradas.map((i) => _palabras[i].texto).toList(),
    });
    if (_encontradas.length == _palabras.length) {
      await _guardarRecompensa();
    } else {
      final siguiente = List.generate(
        _palabras.length,
        (i) => i,
      ).firstWhere((i) => !_encontradas.contains(i));
      _seleccionar(siguiente);
    }
  }

  Future<void> _guardarRecompensa() async {
    if (_guardando || _terminado) return;
    setState(() {
      _guardando = true;
      _mensaje = 'Guardando tu logro…';
    });
    try {
      final resultado = await AppDependencies.jugadorController.completarNivel(
        JuegoNivel.crucigrama,
        widget.nivel,
      );
      if (mounted) {
        setState(() {
          _terminado = true;
          _mensaje = '¡Crucigrama completo! ${resultado.mensajePremio}';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _mensaje =
              'No se pudo guardar. Comprueba Internet y reinténtalo.',
        );
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  int get _tamano {
    int maximo = 1;
    for (final palabra in _palabras) {
      final finFila =
          palabra.fila + (palabra.horizontal ? 0 : palabra.texto.length);
      final finCol =
          palabra.columna + (palabra.horizontal ? palabra.texto.length : 0);
      if (finFila > maximo) maximo = finFila;
      if (finCol > maximo) maximo = finCol;
    }
    return maximo;
  }

  @override
  Widget build(BuildContext context) => partida(
    iniciada: _encontradas.isNotEmpty || _respuesta.text.isNotEmpty,
    guardando: _guardando,
    terminada: _terminado,
    mostrarPremio: false,
    titulo: 'Crucigrama del río',
    subtitulo: '¡Encuentra una palabra a la vez!',
    children: [
      Text(
        '${_encontradas.length} DE ${_palabras.length} PALABRAS · NIVEL ${widget.nivel}'
        '${_terminado ? "" : " · +${AppDependencies.jugadorController.premioDisponible(JuegoNivel.crucigrama, widget.nivel)} 💧"}',
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.azulOscuro,
          fontWeight: FontWeight.w900,
        ),
      ),
      const SizedBox(height: 10),
      TweenAnimationBuilder<double>(
        tween: Tween(end: _encontradas.length / _palabras.length),
        duration: const Duration(milliseconds: 450),
        builder: (context, valor, _) => LinearProgressIndicator(
          value: valor,
          minHeight: 11,
          borderRadius: BorderRadius.circular(15),
          color: AppColors.naturaleza,
          backgroundColor: Colors.white,
        ),
      ),
      const SizedBox(height: 18),
      AlojarioCard(
        child: LayoutBuilder(
          builder: (context, c) {
            final tamano = _tamano;
            final lado = (c.maxWidth - 12) / tamano;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int f = 0; f < tamano; f++)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (int col = 0; col < tamano; col++)
                        _casilla(f, col, lado),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
      const SizedBox(height: 12),
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: AlojarioCard(
          key: ValueKey(_mensaje),
          color: AppColors.crema,
          child: Text(
            _mensaje,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.texto,
            ),
          ),
        ),
      ),
      const SizedBox(height: 17),
      for (int i = 0; i < _palabras.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            decoration: BoxDecoration(
              color: _encontradas.contains(i)
                  ? _palabras[i].color
                  : _seleccionada == i
                  ? const Color(0xFFE2F7FF)
                  : Colors.white,
              border: Border.all(
                color: _seleccionada == i
                    ? AppColors.azulRio
                    : Colors.transparent,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Material(
              color: Colors.transparent,
              child: Material(
                color: Colors.transparent,
                child: ListTile(
                  key: Key('pista_$i'),
                  onTap: () => _seleccionar(i),
                  leading: Icon(
                    _encontradas.contains(i)
                        ? Icons.check_circle
                        : Icons.edit_rounded,
                    color: AppColors.azulOscuro,
                  ),
                  title: Text(
                    _palabras[i].pista,
                    style: const TextStyle(
                      color: AppColors.texto,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  trailing: Text(
                    _encontradas.contains(i)
                        ? '✓'
                        : '${_palabras[i].texto.length} letras',
                    style: const TextStyle(color: AppColors.azulOscuro),
                  ),
                ),
              ),
            ),
          ),
        ),
      if (!_terminado && _encontradas.length == _palabras.length) ...[
        const SizedBox(height: 11),
        BotonAlojario(
          texto: _guardando ? 'GUARDANDO…' : 'REINTENTAR GUARDADO',
          onPressed: _guardando ? null : _guardarRecompensa,
        ),
      ] else if (!_terminado) ...[
        const SizedBox(height: 10),
        TextField(
          key: const Key('entrada_crucigrama'),
          controller: _respuesta,
          onChanged: (_) => setState(() {}),
          enabled: !_guardando && !_encontradas.contains(_seleccionada),
          textCapitalization: TextCapitalization.characters,
          maxLength: _palabras[_seleccionada].texto.length,
          onSubmitted: (_) => _comprobar(),
          decoration: InputDecoration(
            labelText: 'Escribe la palabra seleccionada',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
          ),
        ),
        const SizedBox(height: 7),
        BotonAlojario(
          texto: _guardando ? 'GUARDANDO…' : 'COMPROBAR ESTA PALABRA',
          onPressed: _guardando || _encontradas.contains(_seleccionada)
              ? null
              : _comprobar,
        ),
      ] else
        AccionesNivel(
          juego: JuegoNivel.crucigrama,
          nivel: widget.nivel,
          crear: (n) => CrucigramaPage(nivel: n),
        ),
    ],
  );

  Widget _casilla(int fila, int col, double lado) {
    final presentes = _palabrasEn(fila, col);
    if (presentes.isEmpty) return SizedBox(width: lado, height: lado);
    final acertada = presentes.where(_encontradas.contains).toList();
    final elegida = presentes.contains(_seleccionada);
    final indice = acertada.isNotEmpty ? acertada.last : _seleccionada;
    final palabra = _palabras[indice];
    final letra = acertada.isNotEmpty
        ? palabra.texto[palabra.horizontal
              ? col - palabra.columna
              : fila - palabra.fila]
        : '';
    return Padding(
      padding: const EdgeInsets.all(2),
      child: InkWell(
        key: Key('celda_${fila}_$col'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => _tocarCelda(fila, col),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 320),
          width: lado - 4,
          height: lado - 4,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: acertada.isNotEmpty
                ? palabra.color
                : elegida
                ? const Color(0xFFBCEFFD)
                : AppColors.fondo,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: elegida ? AppColors.azulOscuro : AppColors.azulRio,
              width: elegida ? 2.5 : 1,
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              letra,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: AppColors.texto,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
