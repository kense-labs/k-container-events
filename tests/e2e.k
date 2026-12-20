import std;
import container_events from "..";
import net;
fn main() {
    let l = net::listen_tcp("127.0.0.1", 0); assert(l > 0); defer net::close(l);
    let fd = net::connect_tcp("127.0.0.1", net::local_port(l), 1000); assert(fd > 0); defer net::close(fd);
    let peer = net::accept(l, 1000); assert(peer > 0 && net::set_timeout(fd, 1000, 1000));
    let first = "\0\0\0\0\x05\x0a\x01c\x18\x01";
    assert(net::write_all(peer, first));
    for j in 1..4 { let frame = str("\0\0\0\0\x07\x0a\x01c\x10"); frame.push(j as u8); frame.push(24); frame.push((j + 1) as u8); assert(net::write_all(peer, frame)); }
    net::close(peer);
    var cursor = container_events::Cursor { .. }; var event = container_events::Event { .. }; var changed = false;
    var pending = str(""); var count = 0;
    loop {
        let n = net::read(fd, pending, 3); assert(n >= 0); if n == 0 { break; }
        let rc = container_events::next_event(pending, 128, event); if rc == 1 { continue; }
        assert(rc == 0 && event.id[..] == "c" && event.kind == count);
        assert(container_events::apply(event, cursor, changed) == 0 && changed);
        assert(container_events::apply(event, cursor, changed) == 0 && !changed);
        let rest = str(pending[event.used..]); pending.clear(); pending.append(rest); count += 1;
    }
    assert(count == 4 && pending.len == 0 && cursor.kind == 3);
    assert(container_events::next_event(first, 128, event) == 0 && container_events::apply(event, cursor, changed) == 5 && cursor.kind == 3);
    assert(container_events::next_event("\0\0\0\0\x07\x0a\x01c\x18\x01\x18\x02", 128, event) == 3);
    assert(container_events::next_event("\0\0\0\0\x0b\x08\xff\xff\xff\xff\xff\xff\xff\xff\xff\x02", 128, event) == 3);
    assert(container_events::next_event("\0\0\0\0\x01\x53", 128, event) == 3);
    assert(container_events::next_event("\0\0\0\0\x01\x54", 128, event) == 3);
    assert(container_events::next_event("\0\0\0\0\x0e\x59\x01\x02\x03\x04\x05\x06\x07\x08\x5d\x01\x02\x03\x04", 128, event) == 3);
    for rc in 6 { assert(container_events::events_diagnostic(rc).len > 0); }
    assert(container_events::events_diagnostic(1) == "incomplete frame"); print("E2E OK");
}
