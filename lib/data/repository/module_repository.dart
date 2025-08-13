import 'package:flutter/material.dart';
import 'package:study_buddy_ai/data/data_provider/module_methdos.dart';
import 'package:study_buddy_ai/models/module.dart';
import 'package:study_buddy_ai/models/result.dart';

class ModuleRepository {
  final ModuleMethdos _moduleMethods;
  ModuleRepository(this._moduleMethods);

  Future<Result?> getAllModules(String courseID) async {
    try {
      final modules = await _moduleMethods.getAllCourseModules(courseID);
      if (modules!.isNotEmpty) {
        return Result.success(modules);
      }
    } catch (e) {
      return Result.error(e.toString());
    }
    return null;
  }

  Future<Result> addModule(
    String courseID,
    String name,
    ModuleType type,
    DateTime startDate,
    int durationInDays,
  ) async {
    try {
      final module = Module(
        moduleID: '',
        courseID: courseID,
        title: name,
        type: type,
        durationInDays: durationInDays,
        startDate: startDate,
        totalTasks: 0,
        completedTasks: 0,
      );
      final savedModule = await _moduleMethods.addUserModule(module);
      return Result.success(savedModule);
    } catch (e) {
      return Result.error(e.toString());
    }
  }

  Future<void> updateModule(Module module) async {
    try {
      await _moduleMethods.updateModule(module);
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> deleteModuleByCourseID(String courseID) async {
    return await _moduleMethods.deleteModulebyCourseID(courseID);
  }

  Future<Result> deleteModule(Module module) async {
    //returning a complete list of course after deleting the seleted course
    try {
      await _moduleMethods.deleteModule(module);
      return Result.success(
        await _moduleMethods.getAllCourseModules(module.moduleID),
      );
    } catch (e) {
      return Result.error(e.toString());
    }
  }
}
