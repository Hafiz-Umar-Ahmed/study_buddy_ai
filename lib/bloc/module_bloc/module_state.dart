part of 'module_bloc.dart';

@immutable
sealed class ModuleState {}

final class ModuleInitial extends ModuleState {}

final class ModuleLoading extends ModuleState {}

final class ModuleSuccess extends ModuleState {
  final List<Module> modules;

  ModuleSuccess({required this.modules});
}

final class ModuleFailure extends ModuleState {
  final String errorMessage;

  ModuleFailure({required this.errorMessage});
}
