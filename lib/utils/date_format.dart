import 'package:intl/intl.dart';

// No locale argument: intl falls back to its built-in en_US data, so no
// initializeDateFormatting() call is needed and months are always English.
final _format = DateFormat('d MMM y');

/// "2 Dec 2026", in the device's local time zone.
String formatDate(DateTime date) => _format.format(date.toLocal());
