namespace rpc_caprpc_core;
import std;

inline fn find_cap(ids: const i64[16]&, count: i64, cap_id: i64) -> i64 {
    for i in count {
        if ids[(i) & 15] == cap_id { return i; }
    }
    return -1;
}
