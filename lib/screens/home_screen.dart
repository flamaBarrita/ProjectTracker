import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:core';
import '../models/project_model.dart';
import 'detalles.dart';
import 'agregar_proyecto.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // funcion para hacer peticion get
  Future<dynamic> fetchProjects() async {
    //importamos url
    final response = await http.get(Uri.parse('${dotenv.env['MOCKAPI_URL']}'));

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      if (jsonResponse is Iterable) {
        return (jsonResponse)
            .map((project) => Project.fromJson(project as Map<String, dynamic>))
            .toList();
      }
      throw Exception('Formatio no válido de respuesta');
    } else {
      throw Exception('Error al cargar proyectos');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Project Tracker')),
      body: FutureBuilder(
        future: fetchProjects(),
        builder: (context, snapshot) {
          //estado de carga
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          //estado de error para app resiliente
          else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cloud_off, size: 60, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    '¡No pudimos conectar!.',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text('Verifica tu conexión e intenta más tarde.'),
                ],
              ),
            );
          }
          //Estado sin datos para guiar al usuario a crear su primer proyecto
          else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('No hay proyectos. ¡Agrega uno!'));
          }
          // estado completado para listar los proyectos
          else {
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final project = snapshot.data![index];
                return ListTile(
                  title: Text(project.name),
                  subtitle: Text("${project.progress}%"),
                  trailing: Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ProjectDetailScreen(project: project),
                    ),
                  ),
                );
              },
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddProjectScreen()),
          );
          // Actualiza la pantalla si regresamos después de crear un proyecto
          if (result == true) {
            setState(() {});
          }
        },
      ),
    );
  }
}
