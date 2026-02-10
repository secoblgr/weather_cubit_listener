import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_cubit/const/constants.dart';
import 'package:weather_cubit/cubits/settings/temp_settings_cubit.dart';
import 'package:weather_cubit/cubits/weather/weather_cubit.dart';
import 'package:weather_cubit/pages/search_page.dart';
import 'package:weather_cubit/pages/settings_dart.dart';
import 'package:weather_cubit/widgets/error_dialog.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? city;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Weather"),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_outlined),
            onPressed: () async {
              final result = await Navigator.push<String>(
                context,
                MaterialPageRoute(builder: (_) => const SearchPage()),
              );

              if (result != null && result.isNotEmpty) {
                setState(() {
                  city = result;
                });
                context.read<WeatherCubit>().fetchWeather(result);
              }
            },
          ),
        ],
      ),
      body: _showWeather(),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.settings),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => SettingsPage()),
          );
        },
      ),
    );
  }

  String showTempature(double temp) {
    final tempUnit = context.watch<TempSettingsCubit>().state.tempUnit;
    if (tempUnit == TempUnit.fahrenheit) {
      return ((temp * 9 / 5) + 32).toStringAsFixed(2) + ' ℉';
    }
    return temp.toStringAsFixed(2) + ' ℃';
  }

  Widget showIcon(String icon) {
    return FadeInImage.assetNetwork(
      placeholder: "lib/assets/images/loading.gif",
      image: "http://$kIconHost/img/wn/$icon@4x.png",
      width: 96,
      height: 96,
    );
  }

  Widget _showWeather() {
    return BlocConsumer<WeatherCubit, WeatherState>(
      listener: (context, state) {
        if (state.status == WeatherStatus.error) {
          errordialog(context, state.error.errMsg);
        }
      },
      builder: (context, state) {
        switch (state.status) {
          case WeatherStatus.initial:
            return const Center(child: Text("Select a city"));

          case WeatherStatus.loading:
            return const Center(child: CircularProgressIndicator());

          case WeatherStatus.error:
            return const Center(child: Text("Select a city"));

          case WeatherStatus.loaded:
            return ListView(
              children: [
                SizedBox(height: MediaQuery.of(context).size.height / 6),
                Text(
                  state.weather.name,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 40, fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      TimeOfDay.fromDateTime(
                        state.weather.lastUpdated,
                      ).format(context),
                      style: TextStyle(fontSize: 20),
                    ),
                    SizedBox(height: 12),
                    Text(
                      "(${state.weather.country})",
                      style: TextStyle(fontSize: 20),
                    ),
                  ],
                ),
                SizedBox(height: 60),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      showTempature(state.weather.temp),
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 20),
                    Column(
                      children: [
                        Text(
                          showTempature(state.weather.tempMin),
                          style: TextStyle(fontSize: 16),
                        ),
                        SizedBox(height: 16),
                        Text(
                          showTempature(state.weather.tempMax),
                          style: TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 40),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Spacer(),
                    showIcon(state.weather.icon),
                    Expanded(
                      flex: 3,
                      child: Text(state.weather.description.toUpperCase()),
                    ),
                    Spacer(),
                  ],
                ),
              ],
            );
        }
      },
    );
  }
}
