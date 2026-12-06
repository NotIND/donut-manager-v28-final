# Donut Manager 2.7 validation

Base: extracted supplied Donut_Manager_2.6_Textured_Final.zip, not a rewrite.

## Executed in this environment

- `node --test` under Node 22.16.0: 46 tests passed (36 retained + 10 new). Existing Java mock lifecycle, HTTP/HTTPS authentication, renderer/asset helpers, diagnostics and recovery tests retained. New tests cover mixed editions, migration, isolated endpoint/cache settings, Bedrock packet payload shapes, incoming chat, game tag persistence, stop, recovery cancellation, retry budget, kick and 401 handling, validation and unsupported feature rejection. These tests use fake clients, not network connections or the real Bedrock serializer.
- JavaScript syntax checks and Bash syntax checks.
- Registry probe `npm view bedrock-protocol version --fetch-retries=0 --fetch-timeout=7000`: failed with EAI_AGAIN (DNS/network unavailable). Installed Bedrock library and transitive dependencies could not be tested.

## Target-host checks (not executed here)

Use Node 24+, run `node scripts/install-bedrock.js` and `node scripts/check-bedrock.js`. The check uses the real installed library to encode command, text and radius packets for each offered version. Module loading and serializer success do not establish a working connection. On a permitted server, test device sign-in, spawning, incoming/outgoing chat, home command, disconnect and one reconnect; then observe idle stability. Check on Ubuntu, Termux, Windows separately. No production test performed. Bedrock engine does not implement full movement physics, sneak, a textured viewer, or UDP SOCKS5. Live AFK duration, farm output and server-specific behavior are unverified. Do not attempt to override server restrictions.

## References used in implementation

- https://github.com/PrismarineJS/bedrock-protocol/tree/3.61.0 — versioned client, authentication flow, transport and command schema.
- https://github.com/PrismarineJS/bedrock-protocol/issues/846 — native discovery problem; this integration uses explicit version and skipPing with JS RakNet.
- https://github.com/PrismarineJS/minecraft-data/blob/master/data/bedrock/1.21.130/proto.yml — modern text and radius packet field definitions.
- https://github.com/PrismarineJS/prismarine-auth — device-code auth.

- Chromium simulated UI check at 390×844 and 1280×900: Java and Bedrock cards, Xbox gamertag, edition selector, hidden unsupported Bedrock controls and no horizontal overflow passed. API responses mocked.

Combined dashboard update: 47 local tests passed, including five-slot assignment capacity across both editions. JavaScript syntax checks passed. No live VPN routing or live Bedrock connection tested for this update. Full browser integration not verified for the combined patch.
