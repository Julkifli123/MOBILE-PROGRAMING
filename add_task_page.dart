import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';
import '../services/api_service.dart';

class AddTaskPage extends StatefulWidget {
  const AddTaskPage({super.key});

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _courseController = TextEditingController();
  final _descriptionController = TextEditingController();

  final ImagePicker _picker = ImagePicker();
  final ApiService _apiService = ApiService();

  DateTime? _deadline;
  String? _photoBase64;
  double? _latitude;
  double? _longitude;

  bool _loading = false;
  bool _locationLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _courseController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
    );

    if (selected != null) {
      setState(() {
        _deadline = selected;
      });
    }
  }

  Future<void> _takePhoto() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 60,
        maxWidth: 1000,
      );

      if (image != null) {
        final bytes = await image.readAsBytes();

        setState(() {
          _photoBase64 = base64Encode(bytes);
        });
      }
    } catch (e) {
      _showMessage('Tidak dapat mengambil foto.');
    }
  }

  Future<void> _getLocation() async {
    setState(() {
      _locationLoading = true;
    });

    try {
      bool enabled = await Geolocator.isLocationServiceEnabled();

      if (!enabled) {
        throw Exception('Layanan lokasi tidak aktif.');
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Izin lokasi tidak diberikan.');
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
      });
    } catch (e) {
      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    }

    if (mounted) {
      setState(() {
        _locationLoading = false;
      });
    }
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    if (_deadline == null) {
      _showMessage('Silakan pilih tanggal tenggat.');
      return;
    }

    setState(() {
      _loading = true;
    });

    final task = Task(
      title: _titleController.text.trim(),
      course: _courseController.text.trim(),
      description: _descriptionController.text.trim(),
      deadline: DateFormat('yyyy-MM-dd').format(_deadline!),
      photoBase64: _photoBase64,
      latitude: _latitude,
      longitude: _longitude,
    );

    try {
      await context.read<TaskProvider>().addTask(task);

      // POST ke JSONPlaceholder sebagai contoh penggunaan API.
      final apiSuccess = await _apiService.addTodo(
        title: task.title,
        completed: false,
      );

      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      _showMessage(
        apiSuccess
            ? 'Tugas berhasil disimpan dan dikirim ke API.'
            : 'Tugas tersimpan secara lokal. Pengiriman API gagal.',
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      _showMessage('Gagal menyimpan tugas.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Tugas'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Card(
              color: Colors.white,
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Informasi Tugas',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),

                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Nama Tugas',
                          prefixIcon: Icon(Icons.assignment_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nama tugas wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _courseController,
                        decoration: const InputDecoration(
                          labelText: 'Mata Kuliah',
                          prefixIcon: Icon(Icons.book_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Mata kuliah wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Deskripsi Tugas',
                          alignLabelWithHint: true,
                          prefixIcon: Icon(Icons.description_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Deskripsi wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),

                      OutlinedButton.icon(
                        onPressed: _selectDate,
                        icon: const Icon(Icons.calendar_month),
                        label: Text(
                          _deadline == null
                              ? 'Pilih Tanggal Tenggat'
                              : DateFormat('dd MMMM yyyy', 'id_ID')
                                  .format(_deadline!),
                        ),
                      ),

                      const SizedBox(height: 18),

                      OutlinedButton.icon(
                        onPressed: _takePhoto,
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: Text(
                          _photoBase64 == null
                              ? 'Ambil Foto Catatan Dosen'
                              : 'Foto Berhasil Diambil',
                        ),
                      ),

                      if (_photoBase64 != null) ...[
                        const SizedBox(height: 12),
                        Image.memory(
                          base64Decode(_photoBase64!),
                          height: 180,
                          fit: BoxFit.contain,
                        ),
                      ],

                      const SizedBox(height: 18),

                      OutlinedButton.icon(
                        onPressed:
                            _locationLoading ? null : _getLocation,
                        icon: const Icon(Icons.location_on_outlined),
                        label: Text(
                          _locationLoading
                              ? 'Mengambil lokasi...'
                              : 'Ambil Koordinat Lokasi',
                        ),
                      ),

                      if (_latitude != null && _longitude != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Latitude: $_latitude\nLongitude: $_longitude',
                          style: const TextStyle(
                            color: Colors.green,
                          ),
                        ),
                      ],

                      const SizedBox(height: 26),

                      SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _loading ? null : _saveTask,
                          child: _loading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : const Text('Simpan Tugas'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
