import 'dart:convert';

import 'package:drift/drift.dart';

/// Stores a `List<String>` as a JSON array in a TEXT column. Single-user local app:
/// a join table per list isn't worth it.
class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) => (jsonDecode(fromDb) as List).cast<String>();

  @override
  String toSql(List<String> value) => jsonEncode(value);
}
