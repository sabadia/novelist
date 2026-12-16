import 'package:http/http.dart' as http;

/// An HTTP client whose responses can be read as they arrive. On desktop and
/// phones the platform client already streams.
http.Client createStreamingClient() => http.Client();
