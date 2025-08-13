import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:study_buddy_ai/models/module.dart';

class ModuleMethdos {
  final _moduleRef = FirebaseFirestore.instance.collection('modules');

  Future<List<Module>?> getAllCourseModules(String courseID) async {
    print('COURSE ID: $courseID');
    final snapshot = await _moduleRef
        .where('courseID', isEqualTo: courseID)
        .get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['moduleID'] = doc.id;
      return Module.fromMap(data);
    }).toList();
  }

  Future<Module> addUserModule(Module module) async {
    final docRef = _moduleRef.doc();
    final newModule = module.copyWith(moduleID: docRef.id);
    await docRef.set(newModule.toMap());
    return newModule;
  }

  Future<void> deleteModule(Module module) async {
    await _moduleRef.doc(module.moduleID).delete();
  }

  Future<void> deleteModulebyCourseID(String courseID) async {
    final snapshot = await _moduleRef
        .where('courseID', isEqualTo: courseID)
        .get();
    if (snapshot.docs.isNotEmpty) {
      for (var snap in snapshot.docs) {
        _moduleRef.doc(snap.id).delete();
      }
    }
  }

  Future<void> updateModule(Module module) async {
    await _moduleRef.doc(module.moduleID).update(module.toMap());
  }
}
