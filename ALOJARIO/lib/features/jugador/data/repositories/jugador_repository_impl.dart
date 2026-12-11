import '../../domain/entities/jugador.dart';
import '../../domain/repositories/jugador_repository.dart';
import '../datasources/jugador_memory_datasource.dart';
import '../models/jugador_model.dart';

class JugadorRepositoryImpl implements JugadorRepository {
  const JugadorRepositoryImpl(this.datasource);
  final JugadorMemoryDataSource datasource;
  @override
  Jugador? obtener() => datasource.leer()?.toEntity();
  @override
  void guardar(Jugador jugador) =>
      datasource.guardar(JugadorModel.fromEntity(jugador));
}
