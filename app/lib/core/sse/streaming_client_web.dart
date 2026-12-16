import 'package:fetch_client/fetch_client.dart';
import 'package:http/http.dart' as http;

/// An HTTP client whose responses can be read as they arrive. In a browser the
/// default client (XMLHttpRequest) hands over the whole body at the end, which
/// would make a stream useless, so this one uses `fetch`.
http.Client createStreamingClient() => FetchClient(mode: RequestMode.cors);
