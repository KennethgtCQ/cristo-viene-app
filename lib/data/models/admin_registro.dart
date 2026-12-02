class AdminRegistro {
  const AdminRegistro({required this.id, required this.datos});
  final String id;
  final Map<String, dynamic> datos;

  String texto(String key, [String fallback = '']) =>
      datos[key] is String ? datos[key] as String : fallback;
  bool booleano(String key, [bool fallback = false]) =>
      datos[key] is bool ? datos[key] as bool : fallback;
  int entero(String key, [int fallback = 0]) =>
      datos[key] is num ? (datos[key] as num).toInt() : fallback;
}
