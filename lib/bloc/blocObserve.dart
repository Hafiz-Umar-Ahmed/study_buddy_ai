import 'package:flutter_bloc/flutter_bloc.dart';

class Blocobserve extends BlocObserver {
  @override
  void onEvent(Bloc bloc, Object? event) {
    super.onEvent(bloc, event);
    print("an event Happened in $bloc the event is $event");
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    // TODO: implement onError
    super.onError(bloc, error, stackTrace);
    print(
      "Error happened in $bloc with error $error and the stacktrace is $stackTrace",
    );
  }

  @override
  void onTransition(Bloc bloc, Transition transition) {
    super.onTransition(bloc, transition);
    print('transition happened in $bloc tranistion was $transition');
  }
}
