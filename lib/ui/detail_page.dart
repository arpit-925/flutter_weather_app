import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:weather_app/widgets/constants.dart';

class DetailPage extends StatelessWidget {
  final List dailyForecast;
  final String location;

  const DetailPage({
    super.key,
    required this.dailyForecast,
    required this.location,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Constants.primaryColor.withOpacity(.2),
      appBar: AppBar(
        title: Text('$location Forecast'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: dailyForecast.length,
        itemBuilder: (context, index) {
          final day = dailyForecast[index];
          final date = DateFormat(
            'EEE, MMM d',
          ).format(DateTime.parse(day['date']));

          return Container(
            margin: const EdgeInsets.only(bottom: 15),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: Constants.linearGradientBlue,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  date,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${day['day']['maxtemp_c'].round()}° / ${day['day']['mintemp_c'].round()}°',
                  style: const TextStyle(color: Colors.white),
                ),
                Text(
                  day['day']['condition']['text'],
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
