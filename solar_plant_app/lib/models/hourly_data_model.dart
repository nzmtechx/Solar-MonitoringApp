class HourlyDataModel {
  final String time;
  final double mw;
  final double mwh;
  final double kv;
  final double poa;

  HourlyDataModel({
    required this.time,
    required this.mw,
    required this.mwh,
    required this.kv,
    required this.poa,
  });

  factory HourlyDataModel.fromMap(Map<String, dynamic> map) {
    return HourlyDataModel(
      time: map['time'] ?? '',
      mw: (map['mw'] ?? 0).toDouble(),
      mwh: (map['mwh'] ?? 0).toDouble(),
      kv: (map['kv'] ?? 0).toDouble(),
      poa: (map['poa'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'time': time,
      'mw': mw,
      'mwh': mwh,
      'kv': kv,
      'poa': poa,
    };
  }
}