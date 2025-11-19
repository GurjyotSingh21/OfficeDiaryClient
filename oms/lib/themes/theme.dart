// import 'package:flutter/material.dart';
// // Using bundled Roboto font from assets/fonts

// class StatusColors extends ThemeExtension<StatusColors> {
//   final Color clockIn;
//   final Color leave;
//   final Color breakTime;
//   final Color afterBreak;
//   final Color clockOut;
//   final Color overtimeIn;
//   final Color overtimeOut;
//   final Color notClockedIn;

//   const StatusColors({
//     required this.clockIn,
//     required this.leave,
//     required this.breakTime,
//     required this.afterBreak,
//     required this.clockOut,
//     required this.overtimeIn,
//     required this.overtimeOut,
//     required this.notClockedIn,
//   });

//   @override
//   StatusColors copyWith({
//     Color? clockIn,
//     Color? leave,
//     Color? breakTime,
//     Color? afterBreak,
//     Color? clockOut,
//     Color? overtimeIn,
//     Color? overtimeOut,
//     Color? notClockedIn,
//   }) {
//     return StatusColors(
//       clockIn: clockIn ?? this.clockIn,
//       leave: leave ?? this.leave,
//       breakTime: breakTime ?? this.breakTime,
//       afterBreak: afterBreak ?? this.afterBreak,
//       clockOut: clockOut ?? this.clockOut,
//       overtimeIn: overtimeIn ?? this.overtimeIn,
//       overtimeOut: overtimeOut ?? this.overtimeOut,
//       notClockedIn: notClockedIn ?? this.notClockedIn,
//     );
//   }

//   @override
//   ThemeExtension<StatusColors> lerp(
//     ThemeExtension<StatusColors>? other,
//     double t,
//   ) {
//     if (other is! StatusColors) return this;
//     return StatusColors(
//       clockIn: Color.lerp(clockIn, other.clockIn, t)!,
//       leave: Color.lerp(leave, other.leave, t)!,
//       breakTime: Color.lerp(breakTime, other.breakTime, t)!,
//       afterBreak: Color.lerp(afterBreak, other.afterBreak, t)!,
//       clockOut: Color.lerp(clockOut, other.clockOut, t)!,
//       overtimeIn: Color.lerp(overtimeIn, other.overtimeIn, t)!,
//       overtimeOut: Color.lerp(overtimeOut, other.overtimeOut, t)!,
//       notClockedIn: Color.lerp(notClockedIn, other.notClockedIn, t)!,
//     );
//   }
// }

// class AppTheme {
//   static const Color primaryColor = Color.fromARGB(255, 76, 66, 211);
//   static const Color secondaryColor = Color.fromARGB(255, 205, 154, 1);

//   // Light theme
//   static ThemeData lightTheme = ThemeData(
//     brightness: Brightness.light,
//     colorScheme: ColorScheme.light(
//       primary: primaryColor,
//       secondary: secondaryColor,
//     ),
//     appBarTheme: const AppBarTheme(
//       backgroundColor: primaryColor,
//       foregroundColor: Colors.white,
//     ),
//     scaffoldBackgroundColor: Colors.white,
//     fontFamily: 'Roboto',
//     textTheme: ThemeData.light().textTheme,
//     inputDecorationTheme: InputDecorationTheme(
//       border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//       filled: true,
//       fillColor: Colors.grey.shade100,
//     ),
//     extensions: [
//       const StatusColors(
//         clockIn: Colors.green,
//         leave: Colors.red,
//         breakTime: Colors.orange,
//         afterBreak: Colors.blue,
//         clockOut: Colors.purple,
//         overtimeIn: Colors.teal,
//         overtimeOut: Colors.indigo,
//         notClockedIn: Color.fromRGBO(53, 52, 52, 1),
//       ),
//     ],
//   );

//   // Dark theme
//   static final ThemeData darkTheme = ThemeData(
//     brightness: Brightness.dark,
//     colorScheme: ColorScheme.dark(
//       primary: primaryColor,
//       secondary: secondaryColor,
//     ),
//     appBarTheme: const AppBarTheme(
//       backgroundColor: primaryColor,
//       foregroundColor: Colors.white,
//     ),
//     scaffoldBackgroundColor: Color(0xFF121212),
//     fontFamily: 'Roboto',
//     textTheme: ThemeData.dark().textTheme.apply(
//       bodyColor: Colors.white,
//       displayColor: Colors.white,
//     ),
//     inputDecorationTheme: InputDecorationTheme(
//       border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//       filled: true,
//       fillColor: Colors.grey.shade900,
//     ),
//     extensions: [
//       const StatusColors(
//         clockIn: Colors.lightGreen,
//         leave: Colors.redAccent,
//         breakTime: Colors.deepOrange,
//         afterBreak: Colors.lightBlueAccent,
//         clockOut: Colors.deepPurpleAccent,
//         overtimeIn: Colors.cyan,
//         overtimeOut: Colors.indigoAccent,
//         notClockedIn: Colors.white70,
//       ),
//     ],
//   );
// }

import 'package:flutter/material.dart';

class StatusColors extends ThemeExtension<StatusColors> {
  final Color clockIn;
  final Color leave;
  final Color breakTime;
  final Color afterBreak;
  final Color clockOut;
  final Color overtimeIn;
  final Color overtimeOut;
  final Color notClockedIn;

  const StatusColors({
    required this.clockIn,
    required this.leave,
    required this.breakTime,
    required this.afterBreak,
    required this.clockOut,
    required this.overtimeIn,
    required this.overtimeOut,
    required this.notClockedIn,
  });

  @override
  StatusColors copyWith({
    Color? clockIn,
    Color? leave,
    Color? breakTime,
    Color? afterBreak,
    Color? clockOut,
    Color? overtimeIn,
    Color? overtimeOut,
    Color? notClockedIn,
  }) {
    return StatusColors(
      clockIn: clockIn ?? this.clockIn,
      leave: leave ?? this.leave,
      breakTime: breakTime ?? this.breakTime,
      afterBreak: afterBreak ?? this.afterBreak,
      clockOut: clockOut ?? this.clockOut,
      overtimeIn: overtimeIn ?? this.overtimeIn,
      overtimeOut: overtimeOut ?? this.overtimeOut,
      notClockedIn: notClockedIn ?? this.notClockedIn,
    );
  }

  @override
  ThemeExtension<StatusColors> lerp(
    ThemeExtension<StatusColors>? other,
    double t,
  ) {
    if (other is! StatusColors) return this;
    return StatusColors(
      clockIn: Color.lerp(clockIn, other.clockIn, t)!,
      leave: Color.lerp(leave, other.leave, t)!,
      breakTime: Color.lerp(breakTime, other.breakTime, t)!,
      afterBreak: Color.lerp(afterBreak, other.afterBreak, t)!,
      clockOut: Color.lerp(clockOut, other.clockOut, t)!,
      overtimeIn: Color.lerp(overtimeIn, other.overtimeIn, t)!,
      overtimeOut: Color.lerp(overtimeOut, other.overtimeOut, t)!,
      notClockedIn: Color.lerp(notClockedIn, other.notClockedIn, t)!,
    );
  }
}

class AppTheme {
  static const Color primaryColor = Color(0xFFF8A03C);
  static const Color secondaryColor = Color(0xFF5F8CDD);

  static const Color buttonDarkColor = Color(0xFF10162A);
  static const Color buttonLightColor = Color(0xFFE8E9F1);

  static const Color indicationColor = Color(0xFF309BA7);
  static const Color successColor = Color(0xFF9FCD00);
  static const Color failureColor = Color(0xFFEF605B);

  // Light theme
  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: primaryColor,
      secondary: secondaryColor,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color.fromRGBO(183, 183, 179, 1),
      foregroundColor: Color.fromRGBO(35, 35, 35, 1),
    ),
    scaffoldBackgroundColor: Colors.white,
    fontFamily: 'Roboto',
    textTheme: ThemeData.light().textTheme,
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      filled: true,
      fillColor: Colors.grey.shade100,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: buttonDarkColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    extensions: const [
      StatusColors(
        clockIn: Colors.green,
        leave: Colors.red,
        breakTime: Colors.orange,
        afterBreak: Colors.blue,
        clockOut: Colors.purple,
        overtimeIn: Colors.teal,
        overtimeOut: Colors.indigo,
        notClockedIn: Color.fromRGBO(53, 52, 52, 1),
      ),
    ],
  );

  // Dark theme
  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: primaryColor,
      secondary: secondaryColor,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color.fromRGBO(35, 35, 35, 1),
      foregroundColor: Color.fromRGBO(103, 103, 102, 1),
    ),
    scaffoldBackgroundColor: const Color(0xFF121212),
    fontFamily: 'Roboto',
    textTheme: ThemeData.dark().textTheme.apply(
      bodyColor: Colors.white,
      displayColor: Colors.white,
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      filled: true,
      fillColor: Colors.grey.shade900,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: buttonLightColor,
        foregroundColor: Colors.black,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    extensions: const [
      StatusColors(
        clockIn: Colors.lightGreen,
        leave: Colors.redAccent,
        breakTime: Colors.deepOrange,
        afterBreak: Colors.lightBlueAccent,
        clockOut: Colors.deepPurpleAccent,
        overtimeIn: Colors.cyan,
        overtimeOut: Colors.indigoAccent,
        notClockedIn: Colors.white70,
      ),
    ],
  );
}
