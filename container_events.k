namespace container_events;
import std;
import .internal.events_pb;
struct Event { id: u8[..256] = "", kind: i64 = 0, created: i64 = 0, used: i64 = 0 }
struct Cursor { id: u8[..256] = "", kind: i64 = -1, created: i64 = 0 }
inline fn events_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; } if rc == 1 { return "incomplete frame"; } if rc == 2 { return "unsupported compression or length"; }
    if rc == 3 { return "invalid CRI event"; } if rc == 4 { return "wrong container"; } return "stale event or lifecycle gap";
}
// Read one uncompressed gRPC envelope after HTTP/2 DATA reassembly.
fn next_event(wire: const u8[:], limit: i64, out: Event&) -> i64 {
    if limit < 1 || limit > 1048576 { return 2; }
    if wire.len < 5 { return 1; }
    var size = 0; for i in 4 { size = size * 256 + wire[i + 1]; }
    if wire[0] != 0 || size > limit { return 2; } if size + 5 > wire.len { return 1; }
    let msg = wire[5..5 + size]; var fields: events_pb::Field[>..] = []; var pos = 0;
    if events_pb::parse_message(msg, 0, fields, pos) != 0 { return 3; }
    var draft = Event { used: size + 5, .. }; var seen = 0;
    for f in fields {
        if f.number <= 4 {
            let bit = 1 << f.number; if (seen & bit) != 0 { return 3; } seen |= bit;
        }
        if f.number == 1 {
            if f.wire != 2 || f.stop == f.payload || f.stop - f.payload > 256 { return 3; }
            let id = msg[f.payload..f.stop]; for c in id { if c < 33 || c > 126 { return 3; } } draft.id = id;
        } else if f.number == 2 {
            if f.wire != 0 || f.bits > 3 { return 3; } draft.kind = f.bits as i64;
        } else if f.number == 3 {
            if f.wire != 0 || f.bits == 0 || f.bits > 9223372036854775807 { return 3; } draft.created = f.bits as i64;
        } else if (f.number == 4 || f.number == 5) && f.wire != 2 { return 3; }
    }
    if draft.id.len == 0 || draft.created == 0 { return 3; } out = draft; return 0;
}
// Per-ID projections can start mid-stream. Gaps require a status refresh.
inline fn apply(event: const Event&, cursor: Cursor&, changed: bool&) -> i64 {
    if event.id.len == 0 || event.created <= 0 || event.kind < 0 || event.kind > 3 { return 3; }
    if cursor.kind != -1 {
        if cursor.id[..] != event.id[..] { return 4; }
        if event.kind == cursor.kind && event.created == cursor.created { changed = false; return 0; }
        if event.created < cursor.created || event.kind <= cursor.kind { return 5; }
        if cursor.kind == 1 && event.kind == 3 { return 5; }
    }
    cursor = Cursor { event.id, event.kind, event.created }; changed = true; return 0;
}
