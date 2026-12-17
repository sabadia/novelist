# Dart client generator

`openapitools.json` pins the version of [OpenAPI Generator](https://openapi-generator.tech/) that
`scripts/generate_app_client.sh` uses to make the app's client (`dart-dio` with `built_value`) from
`openapi/openapi.json`. Pinning it means a new generator release cannot change the committed output by itself.

The output is committed in [`app/packages/novelist_client`](../../app/packages/novelist_client). App developers
therefore need neither Java nor Node; only a change to the API does, to regenerate it. CI regenerates the client
and fails if the committed copy differs.
