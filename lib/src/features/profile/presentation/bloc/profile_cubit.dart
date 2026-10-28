import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileCubit extends Cubit<String> {
  ProfileCubit() : super('Guest student');
  void reset() => emit('Guest student');
  void updateName(String value) {
    final name = value.trim();
    if (name.isNotEmpty) emit(name);
  }
}
