class ResponseParser {
  ResponseParser._();
  static List<Map<String, dynamic>> list(dynamic data) {
    dynamic value=data;
    if (value is Map) {
      for (final key in ['items','data','results','records','students','teachers','subjects','sessions','lecture_sessions']) {
        if (value[key] is List) { value=value[key]; break; }
      }
    }
    if (value is! List) return <Map<String,dynamic>>[];
    return value.whereType<Map>().map((e)=>Map<String,dynamic>.from(e)).toList();
  }
  static String firstText(Map<String,dynamic> row,List<String> keys,{String fallback=''}) {
    for(final key in keys){final v=row[key]; if(v!=null && v.toString().trim().isNotEmpty)return v.toString();}
    return fallback;
  }
}
