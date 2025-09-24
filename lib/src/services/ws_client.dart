import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';

typedef WsListener = void Function(Map<String,dynamic> event);

class WsClient {
  final String base; // http(s)://host:port
  final String apiKey;
  WebSocketChannel? _ch;

  WsClient({required this.base, required this.apiKey});

  void connect(WsListener onEvent) {
    final wsUrl = base.replaceFirst('http', 'ws') + '/ws/stream?api_key=$apiKey';
    _ch = WebSocketChannel.connect(Uri.parse(wsUrl));
    _ch!.stream.listen((data) {
      try { onEvent(jsonDecode(data)); } catch (_) {}
    }, onError: (_){}, onDone: (){});
  }

  void close() { _ch?.sink.close(); }
}
