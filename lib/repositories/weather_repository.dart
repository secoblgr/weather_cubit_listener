import 'package:weather_cubit/exceptions/weather_exception.dart';
import 'package:weather_cubit/models/custom_errors.dart';
import 'package:weather_cubit/models/direct_geocoding.dart';
import 'package:weather_cubit/models/weather.dart';
import 'package:weather_cubit/services/weather_api_services.dart';

class WeatherRepository {
  final WeatherApiServices weatherApiServices;

  WeatherRepository({required this.weatherApiServices});

  Future<Weather> fetchWeather(String city) async {
    try {
      final DirectGeocoding directGeocoding = await weatherApiServices
          .getDirectGeocoding(city);
      final Weather tempWeather = await weatherApiServices.getWeather(
        directGeocoding,
      );

      final Weather weather = tempWeather.copyWith(
        name: directGeocoding.name,
        country: directGeocoding.country,
      );

      return weather;

    } on WeatherException catch (e) {
      throw CustomErrors(errMsg: e.message);
    } catch (e) {
      throw CustomErrors(errMsg: e.toString());
    }
  }
}
