import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_cubit/models/custom_errors.dart';
import 'package:weather_cubit/models/weather.dart';
import 'package:weather_cubit/repositories/weather_repository.dart';

part 'weather_state.dart';

class WeatherCubit extends Cubit<WeatherState> {
  final WeatherRepository weatherRepository;

  WeatherCubit({required this.weatherRepository})
    : super(WeatherState.initial());

  Future<void> fetchWeather(String city) async {
    emit(state.copyWith(status: WeatherStatus.loading));

    try {
      final Weather weather = await weatherRepository.fetchWeather(city);
      emit(state.copyWith(status: WeatherStatus.loaded,weather: weather));
      print(state);

    } on CustomErrors catch (e) {
      emit(state.copyWith(status: WeatherStatus.error, error: e));
      print(state);
    }
  }
}
