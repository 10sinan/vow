import 'dart:async';
import 'dart:io';

/// The Firebase services whose SDKs only speak plain HTTP to an emulator, with
/// the port each one uses on the phone.
enum RelayedService {
  auth(9099),
  storage(9199),
  functions(5001);

  new(this.port);

  final int port;
}

/// Listens on the phone's own loopback address and passes requests on to the
/// backend over HTTPS, so nothing leaves the phone unencrypted (prompt 12 D3).
class BackendRelay {
  new(this.target, {HttpClient? client})
    : _client = (client ?? HttpClient())
        ..autoUncompress = false
        ..connectionTimeout = const Duration(seconds: 15);

  /// Where the gateway is, e.g. `https://name.ngrok-free.dev`.
  final Uri target;
  final HttpClient _client;
  final List<HttpServer> _servers = [];

  /// Read by functions/scripts/gateway.mjs.
  static const serviceHeader = 'x-vow-service';

  // These belong to one connection, or are set by the client itself.
  static const Set<String> _skipped = {
    HttpHeaders.hostHeader,
    HttpHeaders.connectionHeader,
    HttpHeaders.transferEncodingHeader,
    HttpHeaders.contentLengthHeader,
    HttpHeaders.upgradeHeader,
    HttpHeaders.expectHeader,
    'keep-alive',
    serviceHeader,
  };

  Future<void> start() async {
    for (final service in RelayedService.values) {
      await listen(service, service.port);
    }
  }

  /// Serves [service] on [port] (0 picks a free one) and returns the port.
  Future<int> listen(RelayedService service, int port) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
    server
      ..autoCompress = false
      ..listen((request) => unawaited(_forward(service, request)));
    _servers.add(server);
    return server.port;
  }

  Future<void> close() async {
    for (final server in _servers) {
      await server.close(force: true);
    }
    _client.close(force: true);
  }

  Future<void> _forward(RelayedService service, HttpRequest request) async {
    final response = request.response;
    var started = false;
    try {
      final outgoing = await _client.openUrl(
        request.method,
        target.replace(
          path: request.uri.path,
          query: request.uri.hasQuery ? request.uri.query : null,
        ),
      );
      outgoing
        ..followRedirects = false
        ..contentLength = request.contentLength;
      _copy(request.headers, outgoing.headers);
      outgoing.headers.set(serviceHeader, service.name);
      await outgoing.addStream(request);

      final incoming = await outgoing.close();
      response
        ..statusCode = incoming.statusCode
        ..contentLength = incoming.contentLength;
      _copy(incoming.headers, response.headers);
      started = true;
      await response.addStream(incoming);
    } on Exception {
      // The computer or the connection is down. Once the answer has begun,
      // closing it is all that is left to do.
      if (!started) response.statusCode = HttpStatus.badGateway;
    }
    try {
      await response.close();
    } on Exception {
      // The SDK has hung up, or the answer stayed shorter than announced.
    }
  }

  void _copy(HttpHeaders from, HttpHeaders to) {
    from.forEach((name, values) {
      if (_skipped.contains(name)) return;
      to.removeAll(name);
      for (final value in values) {
        to.add(name, value);
      }
    });
  }
}
