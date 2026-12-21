# The runtime OTP must match the builder's. The ghcr gleam image is erlang:<OTP>-alpine plus
# /bin/gleam and lags OTP patch releases, so both stages use erlang:29.2.0-alpine and the
# builder copies gleam in.
FROM ghcr.io/gleam-lang/gleam:v1.19.2-erlang-alpine AS gleam-bin

FROM erlang:29.2.0-alpine AS build
COPY --from=gleam-bin /bin/gleam /bin/gleam
# sqlight's esqlite compiles its SQLite NIF from C.
RUN apk add --no-cache build-base
WORKDIR /app
# Dependencies compile in a layer keyed on the manifest alone, so a source change reuses it.
# Drop the stub's build too: COPY keeps the checkout's older mtimes, so gleam would keep it.
COPY gleam.toml manifest.toml ./
RUN mkdir src && echo 'pub fn main() { Nil }' > src/<app_name_snake>.gleam && gleam build \
  && rm -rf src build/dev/erlang/<app_name_snake>
COPY . .
RUN gleam build
# `gleam export erlang-shipment` always recompiles every dependency from scratch, so ship the
# build above instead, laid out like a shipment (dev-only packages included).
RUN set -e; mkdir /shipment; cd build/dev/erlang; for ebin in */ebin; do \
      p=${ebin%/ebin}; mkdir /shipment/$p; cp -r $ebin /shipment/$p/; \
      if [ -d $p/priv ]; then cp -r $p/priv /shipment/$p/; fi; \
    done

FROM erlang:29.2.0-alpine
WORKDIR /app
COPY --from=build /shipment ./
EXPOSE 8000
ENV PORT=8000
# Sized for an idle app on a shared host: one scheduler, one dirty CPU and one dirty IO thread,
# no busy waiting, the minimal allocator profile. About 20% less memory (server ADR 0002).
ENV ERL_FLAGS="+S 1:1 +SDcpu 1:1 +SDio 1 +A 1 +sbwt none +sbwtdcpu none +sbwtdio none +Mea min"
# What the entrypoint.sh of `gleam export erlang-shipment` runs.
ENTRYPOINT ["sh", "-c", "exec erl -pa /app/*/ebin -eval '<app_name_snake>@@main:run(<app_name_snake>)' -noshell"]
