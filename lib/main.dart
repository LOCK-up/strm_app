import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'services/auth_service.dart';
import 'services/db_helper.dart';
import 'services/sync_service.dart';
import 'services/api_service.dart';
import 'models/task_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    print("Firebase init error: $e");
  }
  runApp(const STRMApp());
}

class STRMApp extends StatelessWidget {
  const STRMApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'STRM Agent App',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const LoginScreen(),
    );
  }
}

// --- LOGIN SCREEN ---
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService _auth = AuthService();
  bool _isLoading = false;

  void _handleLogin() async {
    setState(() => _isLoading = true);
    String? result = await _auth.login(
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );
    setState(() => _isLoading = false);

    if (result == "Success") {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const DashboardScreen()));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $result")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("STRM Login")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.security, size: 80, color: Colors.blue),
            const SizedBox(height: 20),
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: "Email", border: OutlineInputBorder())),
            const SizedBox(height: 15),
            TextField(controller: _passwordController, obscureText: true, decoration: const InputDecoration(labelText: "Password", border: OutlineInputBorder())),
            const SizedBox(height: 25),
            _isLoading 
              ? const CircularProgressIndicator() 
              : ElevatedButton(onPressed: _handleLogin, child: const Text("Login as Agent")),
          ],
        ),
      ),
    );
  }
}

// --- DASHBOARD SCREEN ---
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DBHelper _dbHelper = DBHelper();
  final SyncService _syncService = SyncService();
  final APIService _apiService = APIService();
  
  List<Task> _tasks = [];
  String _apiData = "Loading Daily Mission...";

  @override
  void initState() {
    super.initState();
    _loadTasks();
    _loadApiData();
  }

  void _loadTasks() async {
    final tasks = await _dbHelper.getAllTasks();
    setState(() => _tasks = tasks);
  }

  void _loadApiData() async {
    final data = await _apiService.fetchAgentTip();
    setState(() => _apiData = data);
  }

  void _addTask() async {
    // Generate a simple unique ID
    String newId = DateTime.now().millisecondsSinceEpoch.toString();
    Task newTask = Task(id: newId, title: "Field Report $newId", description: "Checked sector offline.");
    await _dbHelper.insertTask(newTask);
    _loadTasks();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Task Saved Locally!")));
  }

  void _syncData() async {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Syncing...")));
    String result = await _syncService.syncTasksToCloud();
    _loadTasks(); // Refresh UI to show updated sync status
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Agent Dashboard"),
        actions: [
          IconButton(icon: const Icon(Icons.cloud_upload), onPressed: _syncData),
        ],
      ),
      body: Column(
        children: [
          // API Data Card
          Card(
            margin: const EdgeInsets.all(10),
            color: Colors.blue.shade50,
            child: Padding(
              padding: const EdgeInsets.all(15.0),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.blue),
                  const SizedBox(width: 10),
                  Expanded(child: Text(_apiData, style: const TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text("Local Tasks (Offline Mode)", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          // Task List (SQLite)
          Expanded(
            child: ListView.builder(
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                final task = _tasks[index];
                return ListTile(
                  leading: Icon(task.isSynced == 1 ? Icons.cloud_done : Icons.cloud_off, 
                                color: task.isSynced == 1 ? Colors.green : Colors.red),
                  title: Text(task.title),
                  subtitle: Text(task.description),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTask,
        child: const Icon(Icons.add),
      ),
    );
  }
}