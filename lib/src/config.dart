class AppConfig {
  static final String baseUrl = const String.fromEnvironment(
    'EDGE_URL',
    defaultValue: 'http://127.0.0.1:8080',
  );

  static final String apiKey = const String.fromEnvironment(
    'EDGE_API_KEY',
    defaultValue: 'dev',
  );

  static String get wsUrl {
    final u = Uri.parse(baseUrl);
    final scheme = (u.scheme == 'https') ? 'wss' : 'ws';
    return '$scheme://${u.authority}/ws/stream?api_key=$apiKey';
  }

  static Map<String, String> get headers => {
    'X-API-Key': apiKey,
    'Content-Type': 'application/json',
  };
}
