import '../../domain/entities/resultado_actividad.dart';

extension MensajeActividad on ResultadoActividad {
  String get mensajePremio {
    if (premio > 0) return '¡Ganaste +$premio gotitas!';
    if (yaCobrada) return 'Ya habías cobrado esta recompensa.';
    return 'Progreso registrado sin nuevas gotitas.';
  }
}
