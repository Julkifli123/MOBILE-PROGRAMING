import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';
import '../services/api_service.dart';
import '../widgets/task_card.dart';
import 'add_task_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  final ApiService _apiService = ApiService();

  late Future<List<Map<String, dynamic>>> _apiFuture;

  @override
  void initState() {
    super.initState();
    _apiFuture = _apiService.getTodos();
  }

  void _openAddTask() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddTaskPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'MyTask',
          style: TextStyle(
            color: Color(0xFF5B5FEF),
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () {
              provider.loadTasks();
              setState(() {
                _apiFuture = _apiService.getTodos();
              });
            },
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 12),
        ],
      ),

      body: _selectedIndex == 0
          ? _buildDashboard(provider)
          : const ProfilePage(),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          if (index == 1) {
            _openAddTask();
            return;
          }

          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Tambah',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildDashboard(TaskProvider provider) {
    return RefreshIndicator(
      onRefresh: () async {
        await provider.loadTasks();
        setState(() {
          _apiFuture = _apiService.getTodos();
        });
      },
      child: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Text(
            'Selamat Datang di MyTask!',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Kelola tugas kuliah dan tenggat waktu Anda.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: _statCard(
                  'Total Tugas',
                  provider.totalTasks.toString(),
                  Icons.assignment_outlined,
                  const Color(0xFF5B5FEF),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _statCard(
                  'Selesai',
                  provider.completedTasks.toString(),
                  Icons.check_circle_outline,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _statCard(
                  'Belum Selesai',
                  provider.pendingTasks.toString(),
                  Icons.pending_actions,
                  Colors.orange,
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tugas Saya',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton.icon(
                onPressed: _openAddTask,
                icon: const Icon(Icons.add),
                label: const Text('Tambah'),
              ),
            ],
          ),

          if (provider.isLoading)
            const Padding(
              padding: EdgeInsets.all(30),
              child: Center(
                child: CircularProgressIndicator(),
              ),
            )
          else if (provider.error != null)
            _errorMessage(provider.error!)
          else if (provider.tasks.isEmpty)
            _emptyTasks()
          else
            ...provider.tasks.map(
              (task) => TaskCard(task: task),
            ),

          const SizedBox(height: 28),

          const Text(
            'Contoh Data dari API',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          FutureBuilder<List<Map<String, dynamic>>>(
            future: _apiFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (snapshot.hasError) {
                return _errorMessage(
                  'Data API tidak dapat dimuat. Periksa koneksi internet.',
                );
              }

              final todos = snapshot.data ?? [];

              return Column(
                children: todos.map((todo) {
                  return Card(
                    color: Colors.white,
                    child: ListTile(
                      leading: const Icon(
                        Icons.cloud_outlined,
                        color: Color(0xFF5B5FEF),
                      ),
                      title: Text(
                        todo['title']?.toString() ?? '',
                      ),
                      subtitle: Text(
                        todo['completed'] == true
                            ? 'Selesai'
                            : 'Belum selesai',
                      ),
                      trailing: Icon(
                        todo['completed'] == true
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: todo['completed'] == true
                            ? Colors.green
                            : Colors.orange,
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _statCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      color: Colors.white,
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 25),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyTasks() {
    return Card(
      color: Colors.white,
      child: const Padding(
        padding: EdgeInsets.all(28),
        child: Column(
          children: [
            Icon(
              Icons.assignment_outlined,
              size: 48,
              color: Colors.grey,
            ),
            SizedBox(height: 12),
            Text('Belum ada tugas'),
            Text(
              'Tekan tombol Tambah untuk membuat tugas baru.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorMessage(String message) {
    return Card(
      color: Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          message,
          style: const TextStyle(color: Colors.red),
        ),
      ),
    );
  }
}
