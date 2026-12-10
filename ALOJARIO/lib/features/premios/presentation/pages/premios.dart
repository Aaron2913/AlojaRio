
import 'package:flutter/material.dart';
import 'package:alojario/features/premios/domain/usecases/evaluar_medallas.dart';

class Premios extends StatelessWidget {
  final int puntaje;
  final bool misionCompletada;

  const Premios({
    super.key,
    required this.puntaje,
    required this.misionCompletada,
  });

  @override
  Widget build(BuildContext context) {
    final medallas = EvaluarMedallas()(
      mejorPuntaje: puntaje,
      misionCompletada: misionCompletada,
    );
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 231, 247, 255),
      appBar: AppBar(
        title: Text('Mis medallas'),
        backgroundColor: Colors.lightBlue,
      ),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          SizedBox(height: 20),

          Icon(
            Icons.emoji_events,
            size: 100,
            color: Colors.amber,
          ),

          SizedBox(height: 20),

          Text(
            '¡Mis recompensas!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 15),

          Text(
            medallas[0].desbloqueada
                ? 'Mejor puntaje de trivia: $puntaje'
                : 'Todavía no has completado una trivia',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 19),
          ),

          SizedBox(height: 20),

          Text(
            misionCompletada
                ? '¡Completaste la misión Limpia el Río!'
                : 'Misión Limpia el Río pendiente',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              color: misionCompletada
                  ? Colors.green
                  : Colors.grey,
            ),
          ),

          SizedBox(height: 30),

          // PRIMERA MEDALLA
          Card(
            child: ListTile(
              leading: Icon(
                Icons.water_drop,
                size: 45,
                color: Colors.blue,
              ),
              title: Text('Guardián del Agua'),
              subtitle: Text('Completa una trivia del agua'),
              trailing: Icon(
                medallas[0].desbloqueada
                    ? Icons.check_circle
                    : Icons.lock,
                color: medallas[0].desbloqueada
                    ? Colors.green
                    : Colors.grey,
              ),
            ),
          ),

          SizedBox(height: 15),

          // SEGUNDA MEDALLA
          Card(
            child: ListTile(
              leading: Icon(
                Icons.star,
                size: 45,
                color: Colors.amber,
              ),
              title: Text('Experto en Trivia'),
              subtitle: Text('Consigue 3 respuestas correctas'),
              trailing: Icon(
                medallas[1].desbloqueada
                    ? Icons.check_circle
                    : Icons.lock,
                color: medallas[1].desbloqueada
                    ? Colors.green
                    : Colors.grey,
              ),
            ),
          ),

          SizedBox(height: 15),

          // TERCERA MEDALLA
          Card(
            child: ListTile(
              leading: Icon(
                Icons.emoji_events,
                size: 45,
                color: Colors.orange,
              ),
              title: Text('Héroe del Río'),
              subtitle: Text(
                'Responde las 5 preguntas correctamente',
              ),
              trailing: Icon(
                medallas[2].desbloqueada
                    ? Icons.check_circle
                    : Icons.lock,
                color: medallas[2].desbloqueada
                    ? Colors.green
                    : Colors.grey,
              ),
            ),
          ),

          SizedBox(height: 15),

          // CUARTA MEDALLA - LIMPIA EL RÍO
          Card(
            child: ListTile(
              leading: Icon(
                Icons.cleaning_services,
                size: 45,
                color: Colors.teal,
              ),
              title: Text('Protector del Río'),
              subtitle: Text(
                'Completa la misión Limpia el Río',
              ),
              trailing: Icon(
                misionCompletada
                    ? Icons.check_circle
                    : Icons.lock,
                color: misionCompletada
                    ? Colors.green
                    : Colors.grey,
              ),
            ),
          ),

          SizedBox(height: 35),

          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text('VOLVER AL INICIO'),
          ),
        ],
      ),
    );
  }
}
