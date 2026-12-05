class SettingsModel {
  final int packagePrice;
  final int breadsPerPackage;
  final int availablePackages;
  final bool orderingEnabled;

  SettingsModel({
    this.packagePrice = 25000,
    this.breadsPerPackage = 4,
    this.availablePackages = 0,
    this.orderingEnabled = false,
  });

  factory SettingsModel.fromMap(Map<String, dynamic> map) {
    return SettingsModel(
      packagePrice: map['packagePrice'] ?? 25000,
      breadsPerPackage: map['breadsPerPackage'] ?? 4,
      availablePackages: map['availablePackages'] ?? 0,
      orderingEnabled: map['orderingEnabled'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'packagePrice': packagePrice,
      'breadsPerPackage': breadsPerPackage,
      'availablePackages': availablePackages,
      'orderingEnabled': orderingEnabled,
    };
  }

  SettingsModel copyWith({
    int? packagePrice,
    int? breadsPerPackage,
    int? availablePackages,
    bool? orderingEnabled,
  }) {
    return SettingsModel(
      packagePrice: packagePrice ?? this.packagePrice,
      breadsPerPackage: breadsPerPackage ?? this.breadsPerPackage,
      availablePackages: availablePackages ?? this.availablePackages,
      orderingEnabled: orderingEnabled ?? this.orderingEnabled,
    );
  }
}

class ScheduleModel {
  final String day;
  final String startTime;
  final String endTime;

  ScheduleModel({
    required this.day,
    required this.startTime,
    required this.endTime,
  });

  factory ScheduleModel.fromMap(Map<String, dynamic> map) {
    return ScheduleModel(
      day: map['day'] ?? '',
      startTime: map['startTime'] ?? '07:00',
      endTime: map['endTime'] ?? '09:00',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'day': day,
      'startTime': startTime,
      'endTime': endTime,
    };
  }
}
