import std;
import container_events from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for kind in 5 { for valid in 2 { for compressed in 2 { for cap in [6, 7] { for cut in 13 {
        var frame = str(""); frame.push(compressed as u8); frame.append("\0\0\0\x07\x0a\x01a\x10"); frame.push(kind as u8); frame.push(24); frame.push(valid as u8);
        var e = container_events::Event { "before", 7, 8, 9 };
        let rc = container_events::next_event(frame[..cut], cap, e);
        let code = if cut < 5 { 1 } else if compressed == 1 || cap == 6 { 2 } else if cut < 12 { 1 } else if kind == 4 || valid == 0 { 3 } else { 0 };
        let post = if code == 0 { e.id[..] == "a" && e.kind == kind && e.created == 1 && e.used == 12 } else { e.id[..] == "before" && e.kind == 7 && e.created == 8 && e.used == 9 };
        law(k, code == 0, rc == 0, rc == code && post); k += 1;
    } } } } }
    for prev in 4 { for kind in 4 { for ts in [1, 2, 3] { for same in 2 {
        var c = container_events::Cursor { "a", prev, 2 }; let e = container_events::Event { if same == 1 { "a" } else { "b" }, kind, ts, 1 }; var change = true;
        let rc = container_events::apply(e, c, change);
        let replay = ts == 2 && prev == kind;
        let advance = ts >= 2 && ((prev == 0 && kind >= 1) || (prev == 1 && kind == 2) || (prev == 2 && kind == 3));
        let ok = same == 1 && (replay || advance);
        let post = if ok { c.kind == kind && c.created == ts && change == advance } else { c.kind == prev && c.created == 2 && change };
        law(k, ok, rc == 0, post && c.id[..] == "a"); k += 1;
    } } } }
}
