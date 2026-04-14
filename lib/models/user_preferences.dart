class UserPreferences {
  final int workStartHour; // e.g. 9 = 9:00 AM
  final int workEndHour;   // e.g. 17 = 5:00 PM
  final int breakIntervalMinutes; // work interval before a break
  final int breakDurationMinutes;
  final bool remindersEnabled;
  final bool calendarSyncEnabled;
  final bool cloudBackupEnabled;

  const UserPreferences({
    this.workStartHour = 9,
    this.workEndHour = 17,
    this.breakIntervalMinutes = 90,
    this.breakDurationMinutes = 15,
    this.remindersEnabled = true,
    this.calendarSyncEnabled = false,
    this.cloudBackupEnabled = false,
  });

  UserPreferences copyWith({
    int? workStartHour,
    int? workEndHour,
    int? breakIntervalMinutes,
    int? breakDurationMinutes,
    bool? remindersEnabled,
    bool? calendarSyncEnabled,
    bool? cloudBackupEnabled,
  }) {
    return UserPreferences(
      workStartHour: workStartHour ?? this.workStartHour,
      workEndHour: workEndHour ?? this.workEndHour,
      breakIntervalMinutes: breakIntervalMinutes ?? this.breakIntervalMinutes,
      breakDurationMinutes: breakDurationMinutes ?? this.breakDurationMinutes,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      calendarSyncEnabled: calendarSyncEnabled ?? this.calendarSyncEnabled,
      cloudBackupEnabled: cloudBackupEnabled ?? this.cloudBackupEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'workStartHour': workStartHour,
        'workEndHour': workEndHour,
        'breakIntervalMinutes': breakIntervalMinutes,
        'breakDurationMinutes': breakDurationMinutes,
        'remindersEnabled': remindersEnabled,
        'calendarSyncEnabled': calendarSyncEnabled,
        'cloudBackupEnabled': cloudBackupEnabled,
      };

  factory UserPreferences.fromJson(Map<String, dynamic> json) => UserPreferences(
        workStartHour: json['workStartHour'] ?? 9,
        workEndHour: json['workEndHour'] ?? 17,
        breakIntervalMinutes: json['breakIntervalMinutes'] ?? 90,
        breakDurationMinutes: json['breakDurationMinutes'] ?? 15,
        remindersEnabled: json['remindersEnabled'] ?? true,
        calendarSyncEnabled: json['calendarSyncEnabled'] ?? false,
        cloudBackupEnabled: json['cloudBackupEnabled'] ?? false,
      );

  String get workStartLabel {
    final h = workStartHour > 12 ? workStartHour - 12 : workStartHour;
    final suffix = workStartHour >= 12 ? 'PM' : 'AM';
    return '$h:00 $suffix';
  }

  String get workEndLabel {
    final h = workEndHour > 12 ? workEndHour - 12 : workEndHour;
    final suffix = workEndHour >= 12 ? 'PM' : 'AM';
    return '$h:00 $suffix';
  }
}
