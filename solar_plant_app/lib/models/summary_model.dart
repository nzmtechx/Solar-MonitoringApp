class SummaryModel {
  final double ambientTemp;
  final String date;
  final double irradiance;
  final double monthlyMWh;
  final double totalMWh;
  final String weatherCondition;
  final double windSpeed;

  SummaryModel({
    required this.ambientTemp,
    required this.date,
    required this.irradiance,
    required this.monthlyMWh,
    required this.totalMWh,
    required this.weatherCondition,
    required this.windSpeed,
  });

  factory SummaryModel.fromMap(Map<String, dynamic> map) {
    return SummaryModel(
      ambientTemp: (map['ambientTemp'] ?? 0).toDouble(),
      date: map['date'] ?? '',
      irradiance: (map['irradiance'] ?? 0).toDouble(),
      monthlyMWh: (map['monthlyMWh'] ?? 0).toDouble(),
      totalMWh: (map['totalMWh'] ?? 0).toDouble(),
      weatherCondition: map['weatherCondition'] ?? '',
      windSpeed: (map['windSpeed'] ?? 0).toDouble(),
    );
  }
}