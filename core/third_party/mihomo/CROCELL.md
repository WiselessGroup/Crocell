# mihomo in Crocell

This is [mihomo](https://github.com/MetaCubeX/mihomo) v1.19.33 (GPL-3.0),
with docs, tests and Docker files left out, plus the fixes below. `core/go.mod`
points at it with a `replace`. The fork, bleach, will take its place; until
then every change here is listed in this table.

| File | Change |
|---|---|
| `component/process/process_linux.go` | `resolveSocketByNetlink` no longer falls back to the last socket of the dump when nothing matches. Upstream pinned connections it could not place on a random process, so a rule for Chrome caught Firefox and Telegram traffic. It now also looks for IPv4 connections among AF_INET6 sockets (`::ffff:a.b.c.d`), which is how Firefox connects, and takes a UDP socket on `0.0.0.0` or `::` when no socket has the exact address, which is how games send. Guarded by `core/engine/process_lookup_linux_test.go`. |
| `component/process/process_linux.go` | `resolveProcessNameByProcSearch` skips a `/proc/<pid>` that vanished between listing and reading it, instead of failing the whole search. Upstream gave up on the first `lstat` error, so a program rule missed whenever any process with a lower pid had just exited. Guarded by `TestProgramLookupWhileProcessesExit`. |
| `listener/sing_tun/server_android.go` | `buildAndroidRules` returns early when TUN comes from a VpnService fd or no package/user lists are set. Upstream always started the package manager, which reads `/data/system/packages.xml`; an ordinary app (anything but CMFA's `cmfa` build) may not, so TUN failed on every connect. |
| `transport/trusttunnel/client.go` | One TLS connection per client (`MaxConnsPerHost: 1`), and its handshake gives up after `DefaultTLSTimeout`, or a swallowed hello would hold every request. A silent connection is pinged after 15 seconds and dropped 10 seconds later. Upstream dials once per request until the first handshake is over, so a page that opens 30 streams opened 30 connections and Russian providers cut the phone off from the server. Guarded by `TestNaiveKeepsOneConnection`, `TestNaiveRecoversFromSwallowedHello` and `TestNaiveNoticesADeadConnection`. |
| `common/convert/v.go`, `converter.go` | Links keep `vcn`, the name the certificate is checked for when it is not the SNI. Upstream reads its neighbour `pcs` and drops this one, so such nodes failed the TLS handshake. A separate XHTTP download keeps a name of its own. Guarded by `TestCertificateNameFromLink`. |
| `component/ca/config.go`, `name_cert_verify.go` | `name-cert-verify` takes several names with commas and accepts a certificate good for any of them, as Xray does with `vcn`. Guarded by `TestCertificateNameFromLink`. |
| `common/convert/converter.go` | A link that does not parse is no longer written to the log whole, with the UUID in it. Guarded by `TestBadLinkStaysOutOfTheLog`. |

## Moving to a newer mihomo

1. Copy the new release over this directory, leaving out the same files.
2. Redo each change from the table and keep the table current.
3. Bump the version in `core/go.mod`'s `require` and run `make test`.
