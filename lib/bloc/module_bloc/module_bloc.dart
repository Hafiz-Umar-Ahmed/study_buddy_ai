import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:study_buddy_ai/data/repository/module_repository.dart';
import 'package:study_buddy_ai/models/module.dart';
import 'package:study_buddy_ai/models/result.dart';

part 'module_event.dart';
part 'module_state.dart';

class ModuleBloc extends Bloc<ModuleEvent, ModuleState> {
  final ModuleRepository _moduleRepo;
  get modules => _modules;
  final List<Module> _modules = [];
  ModuleBloc(this._moduleRepo) : super(ModuleInitial()) {
    on<ModulesRequested>(_onModulesRequested);
    on<ModuleAddRequest>(_onModuleAddRequest);
    on<ModuleUpdateRequest>(_onModuleUpdateRequest);
    on<ModuleDeleteRequest>(_onModuleDeleteRequest);
    on<ModuleDeletebyCourseIDRequest>(_onModuleDeletebyCourseIDRequest);
  }
  void _onModuleDeletebyCourseIDRequest(
    ModuleDeletebyCourseIDRequest event,
    Emitter<ModuleState> emits,
  ) async {
    try {
      _moduleRepo.deleteModuleByCourseID(event.courseID);
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  void _onModuleDeleteRequest(
    ModuleDeleteRequest event,
    Emitter<ModuleState> emit,
  ) async {
    emit(ModuleLoading());
    try {
      final Result result = await _moduleRepo.deleteModule(event.module);
      if (result.isSuccess) {
        _modules.clear();
        _modules.addAll(result.data);
        return emit(ModuleSuccess(modules: _modules));
      }
    } catch (e) {
      return emit(ModuleFailure(errorMessage: e.toString()));
    }
  }

  void _onModuleUpdateRequest(
    ModuleUpdateRequest event,
    Emitter<ModuleState> emit,
  ) async {
    try {
      await _moduleRepo.updateModule(event.updatedModule);
      _modules.clear();
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  void _onModuleAddRequest(
    ModuleAddRequest event,
    Emitter<ModuleState> emit,
  ) async {
    emit(ModuleLoading());
    final String courseID = event.courseID;
    final String? name = event.name;
    final ModuleType? type = event.type;
    final DateTime date = event.startDate;
    final String? duration = event.durationInDays;
    if (name != null && type != null && duration != null) {
      debugPrint('courseID from bloc: $courseID');
      try {
        final Result result = await _moduleRepo.addModule(
          courseID,
          name,
          type,
          date,
          int.parse(duration),
        );
        if (result.isSuccess) {
          _modules.add(result.data);
          // ignore: use_build_context_synchronously
          return emit(ModuleSuccess(modules: _modules));
        } else {
          return emit(
            ModuleFailure(errorMessage: 'There is some error in adding module'),
          );
        }
      } catch (e) {
        return emit(
          ModuleFailure(
            errorMessage:
                'error: ${e.toString()} \n courseID:$courseID name:$name type:$type date:$date duration:$duration',
          ),
        );
      }
    } else {
      return emit(ModuleFailure(errorMessage: 'some Fields are empty'));
    }
  }

  void _onModulesRequested(
    ModulesRequested event,
    Emitter<ModuleState> emit,
  ) async {
    emit(ModuleLoading());
    try {
      final Result? result = await _moduleRepo.getAllModules(event.courseID);
      _modules.clear();
      if (result != null) {
        if (result.isSuccess) {
          _modules.addAll(result.data);
          return emit(ModuleSuccess(modules: _modules));
        } else {
          return emit(
            ModuleFailure(
              errorMessage: 'There is some error retrieving the modules',
            ),
          );
        }
      } else {
        return emit(ModuleInitial());
      }
    } catch (e) {
      return emit(ModuleFailure(errorMessage: e.toString()));
    }
  }
}
