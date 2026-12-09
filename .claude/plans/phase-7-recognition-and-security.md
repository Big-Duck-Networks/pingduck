# Feature: Phase 7, device recognition and network security

Validate every file reference and pattern below against the code before implementing; this plan was written from a
survey of `main` on 2026-11-15 (after #96).

## Goal

Close Fing's two remaining advantages:

1. **Recognition:** most devices on a LAN show a make or model that matches the real device, and an OS where one can be
   known.
2. **Security:** one "Network health" summary that flags risky setups: open admin ports on the router, UPnP port
   mappings, Telnet and other risky services across the LAN, and web admin pages without a login.

**Exit (from `docs/ROADMAP.md`):** on the test LAN, most devices show a make or model that matches the real device, and
the security summary flags a deliberately opened test port.

## Non-goals

- **Blocking or pausing devices** (ARP spoofing). Already ruled out in the roadmap.
- **Trying passwords.** No default-credential checks. They lock accounts, look like an attack and can break devices.
  "Web admin without a login" is as far as it goes.
- **Testing from the internet.** A LAN scan can't see what's reachable from outside. UPnP port mappings are the closest
  signal from inside. An external check is a later idea.
- **Vulnerability scanning** (CVE matching on banners, SMBv1 negotiation, TLS grading). Later, if users ask.
- **UDP port scanning** (SNMP 161, etc.). The core only does TCP connect.
- **WS-Discovery.** Spiked and dropped on 2026-10-13 (`device-recognition-slice.md`).
- **Shared recognition database.** Designed in `shared-recognition.md`, ships after launch. This plan only keeps it
  possible (see the fingerprint decision).

## Where things stand

Facts from the survey, so the tasks below make sense.

**Core (C++, `core/`).**
- `pd_device` (`core/include/pingduck/pingduck.h:63-75`) is a fixed C struct of 1168 bytes. It has ip, mac,
  hostname, vendor, model, services (CSV, 512 bytes), rtt_ms, sources, server (SSDP SERVER header), ttl. New fields
  must be appended after `ttl`. The Rust mirror (`agent/crates/pingduck-core-sys/src/lib.rs`) asserts the layout.
  The Dart bindings come from ffigen.
- **mDNS TXT** is fully parsed into `Instance::txt` (`core/src/mdns.cpp:206-219`). Only a few keys are used (model,
  vendor, friendly name); the rest is dropped when `pd_device` is built.
- **NetBIOS NBSTAT** exists, but only inside `reverse_lookup`'s race with PTR and unicast mDNS
  (`core/src/dns.cpp:196-225`). `parse_nbstat` returns only the first `<00>` name. The workgroup, the `<20>` server
  flag and the MAC are not parsed. A NetBIOS name is tagged `PD_SRC_DNS`.
- **SSDP/UPnP** keeps UPnP types as `upnp:<Type>` in services (so `upnp:WANIPConnection` and
  `upnp:InternetGatewayDevice` already reach the app). It fetches the description XML but drops the LOCATION URL,
  serviceList, controlURL and presentationURL.
- **Port scan:** `pd_port_scan` (`core/src/core.cpp:201-231`) is a TCP connect scan with 32 workers and no banner. It
  can't tell closed from filtered.
- No HTTP banner code, no LLMNR, no DHCP.
- Tests use a custom header-only harness (`core/tests/check.hpp`). There are fuzzers for dns/mdns/ssdp. `core.yml`
  runs Windows, Linux (with pcap), sanitizers, fuzz, Android, macOS and iOS builds.
- Any new `.cpp` needs a forwarder in `packages/pingduck_core/ios/Classes` and `macos/Classes`.

**App (`pingduck_app/`).**
- `Recognizer.of` (`lib/features/recognition/recognition.dart`) is ordered regex rules, first match wins, with three
  confidences (`user`, `known`, `likely`). It reads model, sources, hostname, vendor, server, ttl and `DeviceKind`.
  It never reads services directly, and it has no ports, TXT, NetBIOS or HTTP inputs.
- Recognition runs **only in Node Inspect** (`inspector_screen.dart:95-97`). The overview ledger and the topology show
  the raw vendor and `DeviceKind`.
- `Fingerprint.of` (`lib/features/recognition/fingerprint.dart:15-29`) keys learned labels:
  `v=|m=|s=|r=|t=|h=`.
- **Ports:** the per-device scan in Node Inspect (18 `commonPorts` or 1-1024) is kept only in memory. Risk text lives
  in two lists: `commonPorts` (`diagnostics_controller.dart:11-39`) and `extraKnownPorts`
  (`port_scan_models.dart:31-60`). The inspector's `portInfo()` only checks the first list, so Deep scan misses risk
  text for 135, 161, 6379 and others.
- Nothing scans ports across the LAN. There is no security or health screen.
- Drift schema v6 has no port, finding or recognition tables.
- **Plan:** `plans.security_checks` exists in Supabase (true for Premium and Pro) but nothing reads it. `Plan` in
  `lib/services/plan.dart` doesn't parse it.

**Agent (Rust, `agent/`).**
- It scans every 300 s with `pd_scan(PD_SCAN_DEFAULT | PD_SCAN_ARP)` and syncs `{mac, ip, hostname, vendor, model,
  services, server, ttl}` through `agent_sync` (MAC is the key). On Linux it runs in Docker with host networking,
  `NET_RAW` and `NET_ADMIN`, as root, with libpcap. On Windows it runs as a LocalSystem service with no pcap.
- Only `pd_scan` and a few helpers are bound. There are no port scans, HTTP probes or DHCP.
- `device_events.kind` is limited to `new_device|online|offline|ip_changed`, and `device_id` is NOT NULL. The push
  path (`queue_new_device_alert` → `notify-new-devices` → `push_alerts.dart`) is specific to new devices.

## Decisions

All confirmed by the user on 2026-11-15, including 8 and 9.

1. **Signals in the core, conclusions in Dart.** Keep the rule from the recognition slice: the core and agent collect
   raw signals, the app recognizes and judges. Exception: alerts. The server needs a small risky-port list to raise
   "a risky port opened" events while the phone is closed (milestone 4).
2. **HTTP probing is not in the core.** The core has no TLS library, and adding one for banners isn't worth it. The
   app probes with `dart:io` `HttpClient`, the agent with `ureq` + rustls, which it already ships. Both send the same
   tiny GET and keep the same five facts (status, `Server`, `WWW-Authenticate` present, `<title>`, and whether the page
   has a password field). The parsing rules are short enough to duplicate, and both get one shared set of test vectors
   (`docs/` or `test/fixtures/http_probe/*.txt`).
3. **The fingerprint stays as it is.** Adding ports, NetBIOS or TXT to `Fingerprint.of` would change every key and
   orphan the user's learned labels and the future shared votes. New signals feed `Recognizer` rules, not the
   fingerprint. If a v2 is ever needed, store it next to v1 and look up v2 then v1.
4. **No made-up score.** The health summary shows counts by severity ("2 to fix, 3 to review") and an all-clear state.
   No "87/100".
5. **Severity has three levels:** `high` (fix it: Telnet, an RDP or SMB port mapped to the internet, a database open
   with no auth), `medium` (review: RDP/VNC/FTP on the LAN, web admin without a login, an unknown UPnP mapping) and
   `info` (worth knowing: UPnP enabled, router admin over plain HTTP). Each finding has a one-line "why" and a "how to
   fix" written for a home user.
6. **Dismissing.** Each finding can be marked "Expected" (stored by a stable key, e.g.
   `port:<mac-or-ip>:3389`). It comes back if the facts change (a different port, a new mapping).
7. **Security sweeps only start when the user asks, or from the agent.** The phone never port-scans the whole LAN on
   its own: it costs battery, and some networks (offices, campuses) treat it as an attack. The phone's sweep is the
   "Run check" button. The agent re-runs it every 6 hours.
8. **Free vs Premium (confirmed).** **Free** can run the check on the phone and sees the summary counts and
   every finding's title. **Premium** adds the "how to fix" detail, dismissals, the agent's periodic checks, alerts when
   something new opens, and history. This matches `plans.security_checks` and gives Free users a reason to upgrade
   without hiding that a risk exists.
9. **DHCP fingerprints are Linux agent only at first (confirmed).** On Linux the agent already has libpcap and
   `NET_RAW`. On Windows it would need Npcap (an extra install with its own license) or `SIO_RCVALL` raw sockets. Defer
   Windows.
10. **No Fingerbank data.** Its database isn't free for commercial use. Write a small rule set of our own from option
    55 and option 60 (vendor class) for the common OSes, and grow it from the test LAN. Option 60 alone gives Android
    versions (`android-dhcp-14`) and Windows (`MSFT 5.0`). The same goes for Nmap's OS database (its license limits
    commercial use) and anything taken from Fing: nothing copied, nothing derived from their output.
11. **Our own recognition database: rules are data, not code (2026-11-15).** The rule tables from milestone 2 (and the
    DHCP rules from milestone 5) live in one JSON rule pack. A copy is bundled with the app, and newer packs download
    from Supabase, so a new rule ships the same day without a store release. It grows from three sources: rules we
    write from free sources (IEEE OUI, Apple model identifiers, the IANA service registry, what devices say about
    themselves), captures from our test LAN, and later the shared votes (`shared-recognition.md`), which we review and
    turn into general rules. Recognition itself stays on the phone; the pack only adds patterns.

## Milestones

Each milestone is one or two PRs and leaves `main` releasable.

| # | Milestone | Size | Depends on |
| --- | --- | --- | --- |
| 1 | Core signals: NetBIOS, TXT, UPnP location | M | none |
| 2 | Recognition v2 in the app, as a JSON rule pack | M | 1 |
| 2b | Remote rule pack updates | S | 2 |
| 3 | Network health on the phone | L | 2 for gateway recognition, otherwise none |
| 4 | Agent: ports, HTTP, UPnP mappings, alerts | L | 3 (shares the check engine and lists) |
| 5 | Agent: DHCP fingerprints (Linux) | M | 1, 4 |
| 6 | Exit test on the test LAN, roadmap | S | 1-5 |
| later | Shared recognition (`shared-recognition.md`) | M | after launch |
| later | Vote-to-rule review | S | shared recognition, enough votes |

---

### Milestone 1: Core signals (done 2026-11-15, branch `feat/phase7-core-signals`)

**Why:** the cheapest wins in recognition are signals the core already sees and throws away.

**1.1 NetBIOS as its own signal** (`core/src/dns.cpp`, `core/src/parsers.hpp`, `core/src/icmp.cpp`)
- Extend `parse_nbstat` to return `{name, workgroup, is_server, mac}`: the unique `<00>` name, the group `<00>` name,
  whether a `<20>` entry exists, and the 6-byte unit ID after the name table (skip all-zero).
- Add `PD_SRC_NETBIOS` (bit 5) in `pingduck.h`.
- In sweep enrichment (`icmp.cpp:416-445`), send NBSTAT to every live host on its own, not only as part of the
  reverse-DNS race. Timeout 400 ms, within the existing 64-thread enrichment pool. The race in `reverse_lookup` stays
  for hostnames.
- A NetBIOS MAC fills `mac` when the ARP cache gave none. **This is how Windows PCs get a MAC on Android without the
  agent.** It also gives the OUI vendor.
- Tests: extend `test_parsers.cpp` nbstat cases (group, `<20>`, MAC trailer, truncated table); add NBSTAT replies to
  `fuzz_dns` / `dns.dict`.

**1.2 Append fields to `pd_device`** (`pingduck.h`, after `ttl`, keeping existing offsets)
```c
char netbios[32];     /* "NAME/WORKGROUP" or "NAME" */
char txt[384];        /* allow-listed mDNS TXT pairs, "key=value;key=value" */
char location[160];   /* UPnP description URL (http only, host == ip) */
```
- New size: 1168 + 32 + 384 + 160 = 1744 (`static_assert` in `core.cpp`, the Rust layout test and a Dart `sizeOf` test).
- A host that serves files (`<20>`) gets the service `netbios:file-server` in `services`, instead of a marker in
  `netbios`.
- **TXT allow-list**, in `mdns.cpp`. Only model and OS clues, never ids or names: `md, model, am, ty, usb_MFG,
  usb_MDL, product, rpMd, rpVr, osxvers, srcvers, os, ver, fv, vs, mf, ci` (HomeKit category), `pk` dropped (a key),
  `deviceid`/`id`/`rpBA`/`rpHI` dropped. Keep the first 384 bytes, values truncated to 64.
- `location`: keep the root-device LOCATION already chosen in `note_response`.
- Merge rules (`scan.cpp:51-77`): first non-empty wins for `netbios` and `location`; `txt` is a pair-wise union
  (dedupe by key) capped at 384.

**1.3 Bindings**
- Rust: extend `PdDevice` and `Device` in `pingduck-core-sys/src/lib.rs`, update the layout asserts (size and the new
  offsets). Bind `pd_port_scan` now, since milestone 4 needs it.
- Dart: regenerate `bindings.g.dart` with ffigen; extend `PdDevice` (`packages/pingduck_core/lib/pingduck_core.dart`
  `_fromNative`) with `netbios`, `txt` (as `Map<String, String>`) and `location`.
- No new `.cpp` file, so the iOS/macOS forwarders don't change.

**1.4 Tests and CI:** core unit tests, fuzzers, the `pingduck-core-sys` layout test, the
`packages/pingduck_core/test` round trip. Run `core.yml`, `agent.yml` and `app.yml` by hand (they're
`workflow_dispatch` only).

---

### Milestone 2: Recognition v2 (built 2026-11-15, uncommitted, same branch as milestone 1)

**As built** (differences from the steps below):
- New signal rules are one generic `signals` table, not separate service/txt/netbios/port/http tables: each rule has
  `when` (one or more `field: pattern` conditions, all must match; fields `vendor`, `hostname`, `model`, `server`,
  `service` (any), `netbios`, `ttl` (initial TTL), `txt:<key>`, and reserved `port`, `http.title`, `http.server`,
  `dhcp.vendor`, `dhcp.params` that never match yet, so milestones 3 and 5 need no schema change), `set` (brand,
  model, family, os, osVersion, kind; `$1` is the first condition's group), `confidence`, and an optional `note`.
- `hostWords` stays in code (`fingerprint.dart`), not in the pack: it shapes fingerprint keys (decision 3).
- `DiscoveredDevice` gets `netbios`, `txt`, `location` only; `openPorts` / `http` wait for milestone 3, which
  produces them. Drift v7 stores `txt` as the core's `key=value;key=value` string. `DiscoverySource.netbios` (bit 5).
- A model the device states in TXT (`md`, `ty`, `product`) counts as self-described, so the MAC vendor is its brand
  (`known`), like a model from mDNS or UPnP.
- Lists: `Recognition.summary` ("Google Nest Mini", else family, else brand; a guess if any part is). The device card
  shows it on the identity line with "· likely"; the topology label shows it for devices without a name.
  `recognitionOf()` memoizes per device object (an `Expando`).
- `main()` loads the bundled pack before the first frame; `test/flutter_test_config.dart` does the same for tests.
- Live check on the test LAN (2026-11-15): with the new rules, the Fire TV gained "Amazon". Everything else was
  already recognized or needs ports/HTTP (milestone 3) or DHCP (milestone 5). Added vendor kind rules for GE
  Lighting, Signify (Hue) and Hikvision, which showed kind "unknown".


**2.1 Carry the new signals through the app**
- `DiscoveredDevice`: add `netbios`, `txt` (`Map<String, String>`), `location`, plus `openPorts` (`Set<int>`),
  `portsScannedAt` and `http` (`Map<int, HttpProbe>`) for milestone 3. Merge: a newer non-null value wins. Ports
  replace (they are a snapshot), and keep the scan time.
- Drift v7 (`lib/services/local_storage.dart`): add columns `netbios`, `txt` (JSON), `location`, `open_ports` (CSV),
  `ports_scanned_at`, `http` (JSON). Idempotent column adds like v5/v6, plus a v6→v7 test in
  `local_storage_merge_test.dart`.
- `RemoteDevice` and `mergeRemoteDevices`: read the matching Supabase columns once milestone 4 adds them (nullable, so
  the app works before then).

**2.2 The rule pack** (decision 11)
- One JSON file, `assets/recognition/rules.json`, replaces the constants in `recognition_rules.dart`. The existing
  tables (`brandRules`, `moduleMakers`, `familyRules`, `appleModels`, `hostWords`) move into it as they are, with a
  test that the moved rules give the same results on the current `recognition_test.dart` cases.
- Shape: `{"schema": 1, "version": 12, "tables": {"brand": [...], "service": [...], ...}}`. Each rule has a match
  (`pattern`, a regex, or `equals`, a plain value; plus `field` naming the signal: vendor, hostname, service, txt key,
  netbios, port set, http title/server, dhcp), what it sets (brand / family / model / os / kind / module), and a
  confidence (`known` when the device says it, otherwise `likely`). Enums are strings, checked on load.
- `RulePack.parse(String json)`: validates everything up front and throws on any bad rule, so a broken pack is
  refused whole, never half applied. Limits: at most 4,000 rules, patterns at most 200 chars and compiled once at
  load, files at most 512 KB. Device strings are already capped (TXT values at 64 chars), which bounds regex cost.
- `Recognizer.of(device, pack)` takes the pack instead of reading constants; a `rulePackProvider` holds the active
  one (bundled until a newer valid one loads). `DeviceKind.of` reads the same pack.
- Only patterns live in the pack, never code or logic: the order of evaluation and the confidence ladder stay in
  Dart.

**2.3 New rule tables** (entries in the pack's `signals` table; see "As built")
- `serviceRules`: mDNS or UPnP type → brand / family / kind / OS hint. Examples: `_companion-link` → Apple;
  `_googlecast` → Google Cast; `_hap` → HomeKit accessory; `_esphomelib` → ESPHome (module: Espressif);
  `_sonos` → Sonos; `_amzn-wplay` → Amazon; `_matter` → Matter device; `_workstation` + `_smb` → Linux/NAS;
  `upnp:InternetGatewayDevice` → router.
- `txtRules`: key → field. `rpMd` / `am` (Apple model identifier) → the existing `appleModels` lookup;
  `osxvers=23` → macOS 14; `ty`/`usb_MDL` → printer model (already used for model; now also family); HomeKit `ci` →
  kind (5 lightbulb, 8 switch, 17 camera, …).
- `netbiosRules`: a NetBIOS name means Windows or Samba. `DESKTOP-XXXXXXX` / `LAPTOP-XXXXXXX` → Windows (likely). A
  `<20>` server on a Linux TTL → Samba/NAS. The name itself fills `hostname` when there's none (already happens via
  reverse lookup; now tagged netbios).
- `portRules` (only when ports were scanned; always `likely`): 9100/631/515 → printer; 548 → Mac (AFP); 3389 + 135 +
  445 → Windows; 22 alone + TTL 64 → Linux; 5000/5001 + `_workstation` → Synology DSM; 8123 → Home Assistant;
  32400 → Plex server; 1883/8883 → MQTT broker; 554 + 80 → IP camera; 62078 → iPhone/iPad (lockdown port).
- `httpRules` (once milestone 3 probes): `<title>` and `Server` → brand/product, `known` (the device says it).
  Examples: `Synology DiskStation`, `QNAP`, `RouterOS`, `UniFi`, `pfSense`, `OPNsense`, `OpenWrt` / `LuCI`,
  `Proxmox Virtual Environment`, `TrueNAS`, `Home Assistant`, `Pi-hole`, `HP` / `Brother` / `EPSON` embedded web
  servers, `Hikvision`, `Dahua`, `Reolink`, `TP-Link`, `NETGEAR`, `ASUS`, `Fritz!Box`.
- `DeviceKind.of` reads the same tables (one source, no second substring list). Keep its current checks as the
  fallback.

**2.4 Show recognition outside Node Inspect**
- The overview ledger row and the topology node label use `model ?? family ?? brand ?? vendorName`, with the LIKELY
  styling, so the exit criterion is visible where people look. `Recognizer.of` is pure and cheap. Memoize per device
  in a `recognitionProvider.family(id)` so lists don't recompute on every frame.

**2.5 Tests:** one `recognition_test.dart` case per new rule table using real captures from the test LAN (scrubbed),
the fingerprint test proving keys did not change, and widget tests for the ledger label. Pack tests: the bundled pack
parses; each kind of bad rule (unknown field, bad regex, oversized pattern, unknown schema) refuses the whole pack;
the moved tables give the same results as before. The scrubbed captures live in `test/fixtures/recognition/` and
double as the seed of our own database.

---

### Milestone 2b: Remote rule pack updates

**Why:** with rules as data, a device that shows as unknown can be fixed for everyone the same day.

- **Hosting:** a public Supabase Storage bucket `recognition` with `rules/v1/latest.json` (v1 = pack schema) and a
  detached signature `latest.json.sig`. Public read, writes only with the service role. Packs are published by a
  manual `publish-rules` workflow, never by hand in the dashboard.
- **Signing:** Ed25519. The private key is a GitHub secret used only by `publish-rules`; the public key is a constant
  in the app. The app refuses a pack whose signature doesn't verify, so someone who gets write access to the bucket
  still can't change what devices are called. Needs an Ed25519 package (`cryptography`, pure Dart); `crypto` only does
  hashes.
- **Updates in the app:** at most once a day, after the first scan of the day (never on cold start): GET with
  `If-None-Match`, verify the signature, `RulePack.parse`, and use it only if its `version` is higher than the active
  one. Store the accepted pack (and signature) in the app's support directory and load it on the next start. Any
  failure keeps the current pack, silently. No account or Premium needed; nothing about the user or the network is
  sent.
- **Schema:** an app only reads `rules/v<its schema>/`. A breaking change publishes `v2/` alongside `v1/`, so old apps
  keep updating until they upgrade.
- **Kill switch:** publishing a pack with a higher version and the bundled rules rolls back a bad pack.
- **Workflow checks before publishing:** the pack parses with the same `RulePack.parse` (run `dart test` on it), all
  fixture tests pass with it, and its version is higher than the live one.
- **Tests:** signature check (good, tampered, wrong key), version gating, the stored pack loading on start, and a bad
  download leaving the active pack untouched.

---

### Milestone 3: Network health on the phone

**3.1 One port catalog** (`lib/features/security/domain/port_catalog.dart`)
- Merge `commonPorts` and `extraKnownPorts` into one `PortInfo(port, service, {risk, severity, fix})` list. Both
  `portInfo()` and `lookupPortDetails` read it, which fixes the inspector missing risk text on Deep scans.
- `securityPorts`, the sweep list (about 40): 21, 22, 23, 25, 53, 80, 81, 110, 135, 139, 443, 445, 515, 548, 554,
  631, 1433, 1883, 2049, 3306, 3389, 5000, 5001, 5432, 5900, 6379, 7547 (TR-069), 8000, 8080, 8081, 8123, 8443,
  8883, 9000, 9100, 9200, 27017, 32400, 62078.

**3.2 Security sweep** (`lib/features/security/application/security_sweep.dart`)
- Input: online devices on the current network. For each: `openPorts(ip, securityPorts, timeout: 600ms)`, then an
  HTTP probe on each open web port (80, 81, 443, 5000, 5001, 8000, 8080, 8081, 8443, 9000), then UPnP mappings from
  the gateway.
- Concurrency: 6 hosts at a time (each `openPorts` call runs its own isolate with 32 workers). Expect under about 20 s
  for 50 devices. Cancellable; progress shows "Checking 12 of 41".
- **HTTP probe** (`http_probe.dart`): `GET /` with `HttpClient`, 2 s timeout, at most 1 redirect on the same host,
  64 KB body cap, accept any certificate (we're reading a banner, not trusting it). Keep
  `HttpProbe{status, server, authHeader, title, hasPasswordField, redirectedToLogin}`. LAN IPs only (refuse anything
  outside the scanned CIDR).
- **UPnP mappings** (`upnp_mappings.dart`): fetch the gateway's `location`, find the `WANIPConnection` or
  `WANPPPConnection` service's `controlURL`, then SOAP `GetGenericPortMappingEntry` from index 0 until the
  `SpecifiedArrayIndexInvalid` (713) fault or 128 entries. Keep
  `{externalPort, protocol, internalClient, internalPort, description, enabled, leaseDuration}`. Host must equal the
  gateway IP, like the core's anti-SSRF rule. Read only; never add or delete mappings.
- Results are saved through Drift (milestone 2 columns, plus a `upnp_mappings` table keyed by network). A sweep
  costs no scan quota.

**3.3 Check engine** (`lib/features/security/domain/checks.dart`)
- A pure function: `List<Finding> evaluate(NetworkSnapshot)`, where the snapshot holds devices with recognition,
  ports, probes, mappings and the gateway IP. `Finding{key, severity, title, why, fix, deviceId?, port?}`. Pure and
  fully unit-tested; the agent can't run Dart, so milestone 4's server-side alerts use a separate SQL list (decision 1).
- First checks:

| Check | Severity |
| --- | --- |
| Telnet (23) open on any device | high |
| UPnP mapping to a risky port (23, 445, 3389, 5900, 22, a database) | high |
| Database open (3306, 5432, 6379, 9200, 27017, 1433) | high if no auth hint, else medium |
| Router admin: Telnet or SSH on the gateway | high / medium |
| TR-069 (7547) open on the gateway's LAN side | medium |
| Any other UPnP mapping (names the internal device) | medium |
| RDP, VNC, FTP open | medium |
| Web admin without a login (status 200, no `WWW-Authenticate`, no password field, no login redirect) on an IoT, camera, printer or router | medium |
| MQTT 1883 open (unencrypted broker) | medium |
| SMB 445 on a device that isn't a NAS or PC | medium |
| UPnP IGD enabled on the router | info |
| Router admin page over plain HTTP only | info |
| RTSP 554 open (camera stream) | info |

- Every finding has a stable `key` for dismissals. Text is plain and short (run the no-ai-slop pass from Phase 8 over
  it).

**3.4 UI**
- **Overview card** "Network health": last check time, counts by severity, "Run check" (or "All clear"). Plus a
  `Tools` hub entry.
- **Network health screen** (`lib/features/security/presentation/health_screen.dart`): findings grouped by
  severity; each opens a sheet with why, how to fix, the device (tap to open Node Inspect) and "Mark as expected".
  An "Expected" section at the bottom. A UPnP section lists every mapping.
- **Node Inspect:** the port panel shows the stored ports and their scan time instead of an empty panel, and the
  device's findings appear above it.
- Gating per decision 8: read `security_checks` in `Plan` (`lib/services/plan.dart`) and the `my_plan()` result.
  Locked parts open the paywall. Add "Network security checks" to the paywall benefits
  (`paywall_screen.dart:79-84`).
- Before the first sweep, a one-time explanation: what it does (connects to common ports on your devices) and that
  it can trip alarms on work networks.

**3.5 Tests:** `checks_test.dart` (a case per check, plus dismiss/return), `http_probe_test.dart` against a local
`HttpServer` with fixture pages, `upnp_mappings_test.dart` with recorded SOAP XML (including the 713 fault and a
non-gateway host), sweep controller tests with the fake bridge, and widget tests for the card and screen.

---

### Milestone 4: Agent checks and alerts

**4.1 Agent sweep** (`agent/crates/pingduck-agent/src/security.rs`)
- After every scan, if 6 hours have passed since the last sweep (`PINGDUCK_CHECK_EVERY`, clamped 1-48 h, 0 turns
  it off): port scan each device with a MAC using the same `securityPorts` (copied into Rust, with a test comparing
  it to `test/fixtures/security_ports.txt`, which the Dart test also checks). Then the HTTP probe with `ureq` (2 s
  timeout, certificate checks off for this client only, 64 KB cap) and UPnP mappings from the gateway.
- Run only when the owner's plan has `security_checks` (the RPC below tells it).

**4.2 Supabase** (new migration)
- `devices`: add `netbios text`, `txt jsonb`, `open_ports smallint[]`, `http jsonb`, `ports_scanned_at timestamptz`,
  each with size checks like the existing `server` column.
- `public.upnp_mappings(network_id, protocol, external_port, internal_ip, internal_port, description, enabled,
  first_seen_at, last_seen_at, primary key (network_id, protocol, external_port))`. RLS: the network owner can select.
- `agent_sync` takes the new device fields (coalesce, as today; NetBIOS and TXT come from the normal scan).
- New RPC `agent_report_checks(p_token, p_ports jsonb, p_mappings jsonb)`. It writes the ports and probes per MAC,
  replaces the mapping set, and returns `{enabled: plan.security_checks}`. Writing only when the plan allows it means
  a lapsed subscription stops storing new data.
- Events: extend the `device_events.kind` check with `port_opened` and `mapping_added` (same pattern as
  `20261013130000_play_rtdn.sql`). `port_opened` is raised only for ports on a short server-side risky list
  (`private.risky_ports`: 21, 23, 445, 3389, 5900, databases) that weren't open on the last report. `mapping_added`
  attaches to the device whose IP is `internal_ip`; with no such device there's no event, but the mapping is still
  stored.
- Push: generalise `queue_new_device_alert` to `queue_alert(network, owner, kind, payload)` and add a `kind` to the
  `notify-new-devices` body. Keep the old function as a wrapper so nothing breaks. In the app's `push_alerts.dart`,
  branch on `kind`: "Telnet opened on Living room camera", "Router opened port 3389 to Office PC".
- `supabase/tests/schema_test.sql`: owner-only reads, the plan gate, a risky port raising one event (not two on the
  next report), mapping replacement.

**4.3 App reads agent results:** `RemoteDevice` and `mergeRemoteDevices` take the new columns; the health screen
uses agent data when it's newer than the phone's last sweep and says which ("Checked by Homelab agent, 2 h ago").

**4.4 Tests:** Rust unit tests with a fake scanner and a fake HTTP server (the agent already has a minimal one in
`http.rs`), and SOAP parsing from the same XML fixtures as the app.

---

### Milestone 5: DHCP fingerprints (Linux agent)

**5.1 Core** (`core/src/dhcp.cpp` + parser in `parsers.hpp`; pcap only, `PD_ERR_UNSUPPORTED` elsewhere)
- `pd_dhcp_listen(iface, cb, user)` blocks until `pd_cancel`. BPF `udp and (port 67 or port 68)`. Parse BOOTP
  plus options for DHCPDISCOVER and DHCPREQUEST (53 = 1 or 3). Return
  `pd_dhcp_info{mac, hostname (12), vendor_class (60), params (55 as "1,3,6,15,…"), client_id_type}`.
- It sees broadcasts only: devices joining or rebooting, not unicast renewals. That's enough over days.
- New `.cpp` → add forwarders under `packages/pingduck_core/ios/Classes` and `macos/Classes`, or exclude it from the
  plugin build, since only the agent uses it.
- `fuzz_dhcp` target, parser unit tests with captured packets (Windows 11, Android 14, iOS 18, macOS, a Linux
  dhclient, an ESP32).

**5.2 Agent:** a `dhcp` thread on Linux keeps the last fingerprint per MAC in `state.rs` (it survives restarts) and
adds `dhcp_params` and `dhcp_vendor` to the `agent_sync` entry. Migration: two text columns with length checks.

**5.3 App rules** (`dhcpRules`): option 60 first (`android-dhcp-(\d+)` → Android N known; `MSFT 5.0` → Windows
known; `dhcpcd-…` → Linux), then option 55 exact lists for Windows 10/11, macOS, iOS/iPadOS, Android, ChromeOS
(likely). Build the lists from the test LAN. They are a `dhcp` table in the rule pack (decision 11), so new lists ship
without an app release.

---

### Later: vote-to-rule review (after shared recognition)

**Why:** a vote names one fingerprint; a rule names every device that shows the same signal. This is how our own
database grows past what we can test ourselves.

- A weekly SQL report (a `recognition_candidates` view, service role only) lists fingerprints where the shared vote is
  strong (the `recognize()` threshold) and the current pack disagrees or says nothing, with the vote count.
- To make patterns visible, a vote also carries the allow-listed signals behind the fingerprint: the TXT model keys,
  the UPnP manufacturer and model, the NetBIOS name *shape* (`DESKTOP-*`), the service types. Never MACs, IPs or names
  people chose. This extends `shared-recognition.md` and needs the privacy policy and Play data safety entries
  updated before it ships.
- We review the list by hand and write general rules into the next pack (for example UPnP model `RT-AX86U` → ASUS
  router), with a fixture test each, then `publish-rules`. No automatic promotion: a person approves every rule, which
  also stops vote spam reaching everyone.

---

### Milestone 6: Exit test and docs

1. On the test LAN, list every device with the real make or model next to what PingDuck shows. Exit: most match.
2. Open a real test exposure: enable Telnet on a spare Linux box (`busybox telnetd -p 23`), and add a UPnP mapping
   from a PC with `upnpc -a <pc-ip> 3389 3389 TCP`. Exit: the phone's check flags both, and the agent sends a push
   alert for each within one check interval. Remove both afterwards (`upnpc -d 3389 TCP`).
3. Update `docs/ROADMAP.md` Phase 7 rows, the privacy policy (the agent stores open ports and web page titles
   from your LAN; nothing is sent from the phone's own checks) and the Play data safety form if anything new leaves
   the phone.

---

## Risks

| Risk | Mitigation |
| --- | --- |
| A LAN-wide port scan trips antivirus or IDS on office networks | Started by the user only, with a one-time explanation; small port list; agent default 6 h |
| False "web admin without a login" (single-page apps that log in with JS) | `medium`, worded as "check it asks for a password"; dismissable; tuned against the test LAN |
| `pd_device` grows from 1168 to 1744 bytes | Fine for 4096 devices; layout asserts in Rust and Dart catch mistakes |
| Changing recognition makes some devices look different | Fingerprint unchanged (decision 3); the user's labels always win |
| Android tightening local network access | Check the current Android local network permission rules before release; the sweep uses the same sockets as the scan |
| Battery and time on old phones | 6 hosts at a time, 600 ms timeout, cancellable; measure in the Phase 8 performance pass |
| DHCP rules go stale | Option 60 does most of the work; the option 55 lists are data, easy to extend |
| A bad or tampered remote rule pack mislabels devices | Ed25519 signature checked in the app; strict parse refuses the whole pack; publish workflow runs the fixture tests; a higher-version pack rolls back |
| Regex rules get slow on hostile device strings | Patterns capped at 200 chars and compiled once; device strings already capped; rules are only ours (signed) |

## Open questions

1. Should the agent's sweep also probe HTTPS certificates (self-signed, expired)? Proposed: later.
2. Should "Mark as expected" sync between the phone and Supabase for agent findings? Proposed: yes in milestone 4,
   as a `dismissed_findings(network_id, key)` table, so alerts respect it.
3. Where does the rule pack's signing key live besides the GitHub secret? Proposed: an offline backup in the
   password manager; losing it means shipping a new public key in an app release.
4. Should the remote pack be checked on desktop (Windows agent tray app) too? Proposed: yes, same code, it is the
   same Flutter app.

## Validation

- Core: `cmake -S core -B build && cmake --build build && ctest --test-dir build -LE network`; fuzzers 2 min each.
- Agent: `cargo clippy -- -D warnings && cargo test` in `agent/`.
- App: `flutter analyze && flutter test` in `pingduck_app/`.
- Database: run `supabase/tests/run_tests.sh` (the `database` workflow).
- Live: the milestone 6 checklist on the test LAN with the Pixel and the Linux agent.
