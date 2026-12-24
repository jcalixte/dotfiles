---
name: marque-dns
description: Use when a custom apex domain bought via marque needs DNS pointed at a host, or when a record (TXT, MX, CNAME…) must be added to a marque zone — lists then changes the zone with the marque MCP tools `list_dns_records` and `change_dns_records`; marque's nameservers serve it, so the change is live DNS within about a minute. Skip for `*.apoena.dev` subdomains (wildcard already covers them).
---

<what-to-do>

Run this **only** when the domain is not under `apoena.dev` (a separate apex bought via marque). `*.apoena.dev` is covered by a wildcard: skip. When bootstrapping an app, do this *before* scaffolding so DNS propagates while you work, not at deploy time.

Marque keeps DNS zones in a private atproto space. Edit them only through the marque MCP server (`https://marque.at/mcp`, docs: https://docs.marque.at/mcp/tools/dns-settings/). The tools are deferred: load `mcp__marque__list_dns_records` and `mcp__marque__change_dns_records` with `ToolSearch` (`select:mcp__marque__list_dns_records,mcp__marque__change_dns_records,mcp__marque__get_domain`).

**If the tools are missing**, the server is not connected. Stop and ask the user to run `claude mcp add --transport http --scope user marque https://marque.at/mcp`, then `/mcp` in an interactive session to complete OAuth and grant `dns.read` and `dns.write`. You cannot run that OAuth flow non-interactively.

Note: public `at.marque.dns` records written with `com.atproto.repo.putRecord` are no longer read by marque, and `$MARQUE_APP_PASSWORD` cannot write private zones (the PDS rejects it for `com.atproto.space.*`). Do not use that route.

1. **Check the domain.** `get_domain {domain}` must return `dnsManaged: true` and `dns.records.write` in `access.permissions`. If the domain is not registered, stop: buying is a paid flow the user approves in the browser.
2. **List the zone first, always.** `list_dns_records {domain}`. Records look like `{"name":"@","type":"A","value":"51.77.135.129","ttl":3600}`; MX adds `prio`. Names are relative to the zone (`@`, `*`, `www`, `_atproto`, `_lexicon.lena`); TXT values are unquoted.
3. **Point it at the Coolify host.** Resolve `platform.apoena.dev` (currently `51.77.135.129`, but resolve it rather than trust that). Then `change_dns_records`:

   ```json
   {"domain": "<domain>",
    "add": [
      {"name": "@",   "type": "A",     "value": "<IP>",     "ttl": 3600},
      {"name": "*",   "type": "A",     "value": "<IP>",     "ttl": 3600},
      {"name": "www", "type": "CNAME", "value": "<domain>", "ttl": 3600}]}
   ```

   `*` covers `auth.`, `db.` and any other subdomain. Add only what step 2 did not show. A record that exists with another value goes in `update` as `{"from": <old>, "to": <new>}`; `remove` and `update.from` must match an existing record exactly, so copy them verbatim from step 2. The tool field is `type`, even though the stored zone record calls it `recordType`.
4. **Verify on every marque nameserver** (`cirrus.mqdns.at`, `nimbus.mqdns.app`, `stratus.mqdns.de`; `nameServers` from `get_domain` is authoritative). Changes apply in about a minute. `dig` is not installed in the Paseo container, so use Node:

   ```bash
   node --input-type=module -e '
   import { promises as dns } from "node:dns";
   const d = process.argv[1];
   console.log("platform.apoena.dev", await dns.resolve4("platform.apoena.dev"));
   for (const ns of ["cirrus.mqdns.at", "nimbus.mqdns.app", "stratus.mqdns.de"]) {
     const r = new dns.Resolver();
     r.setServers(await dns.resolve4(ns));
     for (const n of [d, `www.${d}`])
       console.log(ns, n, await r.resolve4(n).catch((e) => e.code));
   }' "$DOMAIN"
   ```

   Where `dig` exists: `dig +short "$DOMAIN" @cirrus.mqdns.at` (repeat for `www.$DOMAIN` and each nameserver).

**`www` must be a CNAME to the apex**: not to the wildcard, and never to an IP (a CNAME to an IP is malformed).

**Tell the caller the `www` record exists.** The Coolify app must register `https://<domain>,https://www.<domain>`. Registering only the apex leaves `www.<domain>` on a certless endpoint: Let's Encrypt never issues for `www` and TLS fails.

</what-to-do>

<supporting-info>

Whatever the domain, it must resolve to the target host before a Coolify app is created, or Coolify's Let's Encrypt step fails.

- **`*.apoena.dev` subdomains** are covered by the wildcard; nothing to do here. Before deploying, check that `<subdomain>.apoena.dev` resolves to the same IP as `platform.apoena.dev`.
- **Custom marque domains** (separate apex, e.g. `typoena.app`) are what this skill provisions. `mcp__marque__list_domains` lists every domain the account owns.

## Adding one record to an existing zone (TXT, MX, …)

`change_dns_records` touches only the records you pass, so adding to a busy zone (`apoena.dev` holds SPF, DKIM, DMARC, `_atproto`, MX) leaves the rest alone. List the zone first anyway, to avoid duplicates and to copy exact records for `update` or `remove`.

For an atproto handle on a marque domain, prefer `mcp__marque__configure_atproto_handle` over a hand-written `_atproto` TXT.

## Wildcard trap

The `*` record answers for every name that has no record of its own, so typos resolve too, and Let's Encrypt HTTP-01 works for any new subdomain. It stops answering as soon as the name exists explicitly (RFC 4592):

- **Explicit record on the name.** A TXT or MX on `<sub>.<domain>` makes that name exist; the wildcard no longer answers other types for it, so `<sub>.<domain>` loses its A record.
- **Record below the name.** A record under `<x>.<sub>.<domain>` (e.g. `_lexicon.lena.apoena.dev`) makes `<sub>` an existing empty name, with the same effect.

Either way, the app on `<sub>.<domain>` goes offline. Before such a write, check whether `<sub>.<domain>` resolves only through the wildcard; if so, add an explicit `<sub>` A record (IP of `platform.apoena.dev`) in the same `change_dns_records` call, as `apoena.dev` does for `lena`. After the write, check both names on every marque nameserver.

</supporting-info>
