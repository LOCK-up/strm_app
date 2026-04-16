import 'package:cloud_firestore/cloud_firestore.dart';
import 'db_helper.dart';
import '../models/task_model.dart';

class SyncService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DBHelper _dbHelper = DBHelper();

  Future<String> syncTasksToCloud() async {
    try {
      List<Task> unsyncedTasks = await _dbHelper.getUnsyncedTasks();
      
      if (unsyncedTasks.isEmpty) {
        return "Everything is already synced!";
      }

      for (var task in unsyncedTasks) {
        // Push to Cloud
        await _firestore.collection('tasks').doc(task.id).set(task.toMap());
        
        // Update local SQLite so it doesn't sync again
        task.isSynced = 1;
        await _dbHelper.insertTask(task); 
      }
      return "Synced ${unsyncedTasks.length} tasks successfully!";
    } catch (e) {
      return "Sync failed: Make sure you have internet. Error: $e";
    }
  }
}