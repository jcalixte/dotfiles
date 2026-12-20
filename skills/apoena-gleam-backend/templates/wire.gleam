//// The JSON the API sends and receives. typebridge writes
//// `<app_name_snake>/wire_json.gleam` (encoders and decoders) and the SPA's
//// `src/lib/wire.ts` from this file; after a change, run in backend/:
////
////   gleam run -m typebridge -- src/<app_name_snake>/wire.gleam src/<app_name_snake>/wire_json.gleam ../src/lib/wire.ts
////
//// A labelled record is a JSON object with camelCase keys, a type whose
//// variants have no fields is a lowercase string, a mixed union is tagged by
//// `kind`, `Option` is nullable, and a type ending in `Input` is a request
//// body that gets a decoder. The full rules:
//// https://hexdocs.pm/typebridge/

pub type Health {
  Health(status: String, version: String)
}
