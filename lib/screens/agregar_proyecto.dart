import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AddProjectScreen extends StatefulWidget {
  @override
  _AddProjectScreenState createState() => _AddProjectScreenState();
}

class _AddProjectScreenState extends State<AddProjectScreen> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _progressController = TextEditingController();

  final ImagePicker _picker = ImagePicker();
  File? _imageFile;
  bool _isLoading = false;
  final cloudName = dotenv.env['CLOUDINARY_CLOUD_NAME'];
  final uploadPreset = dotenv.env['CLOUDINARY_UPLOAD_PRESET'];
  final mockApiUrl = dotenv.env['MOCKAPI_URL'];

  Future<void> _tomarFoto() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 800,
        imageQuality: 85,
      );

      if (photo != null) {
        setState(() {
          _imageFile = File(photo.path);
        });
      }
    } catch (e) {
      print("Error al abrir la cámara: $e");
    }
  }

  Future<String?> _uploadToCloudinary(File image) async {
    try {
      final url = Uri.parse(
        'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
      );

      final request = http.MultipartRequest('POST', url);
      request.fields['upload_preset'] = 'Tracker';

      final multipartFile = await http.MultipartFile.fromPath(
        'file',
        image.path,
      );
      (request.files as dynamic).add(multipartFile);

      final response = await request.send();
      if (response.statusCode == 200) {
        final responseBytes = await response.stream.toBytes();
        final responseString = String.fromCharCodes(
          responseBytes as Iterable<int>,
        );
        final jsonRes = jsonDecode(responseString);
        return jsonRes['secure_url'];
      }
      return null;
    } catch (e) {
      print('Error uploading to Cloudinary: $e');
      return null;
    }
  }

  Future<void> _saveProject() async {
    setState(() => _isLoading = true);

    String? imageUrl;

    if (_imageFile != null) {
      imageUrl = await _uploadToCloudinary(_imageFile!);
    }

    final url = Uri.parse('$mockApiUrl');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': _nameController.text,
          'description': _descriptionController.text,
          'progress': int.tryParse(_progressController.text) ?? 0,
          if (imageUrl != null) 'imageUrl': imageUrl,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error del servidor')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Nuevo Proyecto')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (_imageFile != null)
              Image.file(_imageFile!, height: 200, fit: BoxFit.cover)
            else
              Container(
                height: 200,
                color: Colors.grey[300],
                child: Center(child: Text('Sin imagen')),
              ),
            SizedBox(height: 10),
            ElevatedButton.icon(
              icon: Icon(Icons.camera_alt),
              label: Text('Tomar Foto'),
              onPressed: _tomarFoto,
            ),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: 'Nombre'),
            ),
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(labelText: 'Descripción'),
            ),
            TextField(
              controller: _progressController,
              decoration: InputDecoration(labelText: 'Progreso'),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 20),
            _isLoading
                ? CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _saveProject,
                    child: Text('Guardar Proyecto'),
                  ),
          ],
        ),
      ),
    );
  }
}
