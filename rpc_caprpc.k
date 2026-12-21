namespace rpc_caprpc;
import std;
import .internal.rpc_caprpc_core;

struct CapTable {
    cap_ids:      i64[16]  = [0; 16],
    iface_ids:    i64[16]  = [0; 16],
    alive:        bool[16] = [false; 16],
    calls:        i64[16]  = [0; 16],
    count:        i64      = 0,
    max_pipeline: i64      = 4,
}

struct CapCallResult {
    ok:         bool = false,
    rc:         i64  = 0,
    iface_id:   i64  = 0,
    promise_id: i64  = 0,
}

inline fn new_table(max_pipeline: i64) -> CapTable {
    var mp = max_pipeline;
    if mp < 1 { mp = 1; }
    return CapTable { max_pipeline: mp, .. };
}

inline fn caprpc_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "capability_not_found"; }
    if rc == 2 { return "capability_released_or_revoked"; }
    if rc == 3 { return "invalid_method_id"; }
    if rc == 4 { return "pipeline_depth_exceeded"; }
    return "unknown_caprpc_error";
}

inline fn export_cap(tbl: CapTable&, cap_id: i64, iface_id: i64) -> bool {
    if cap_id <= 0 || iface_id <= 0 || tbl.count >= 16 { return false; }
    if rpc_caprpc_core::find_cap(tbl.cap_ids, tbl.count, cap_id) >= 0 { return false; }
    tbl.cap_ids[(tbl.count) & 15] = cap_id;
    tbl.iface_ids[(tbl.count) & 15] = iface_id;
    tbl.alive[(tbl.count) & 15] = true;
    tbl.calls[(tbl.count) & 15] = 0;
    tbl.count += 1;
    return true;
}

inline fn release_cap(tbl: CapTable&, cap_id: i64) -> bool {
    let idx = rpc_caprpc_core::find_cap(tbl.cap_ids, tbl.count, cap_id);
    if idx < 0 { return false; }
    tbl.alive[(idx) & 15] = false;
    return true;
}

inline fn call_object(tbl: CapTable&, cap_id: i64, method_id: i64, pipeline_depth: i64) -> CapCallResult {
    let idx = rpc_caprpc_core::find_cap(tbl.cap_ids, tbl.count, cap_id);
    if idx < 0 {
        return CapCallResult { ok: false, rc: 1, .. };
    }
    if !tbl.alive[(idx) & 15] {
        return CapCallResult { ok: false, rc: 2, .. };
    }
    if method_id < 0 || method_id > 255 {
        return CapCallResult { ok: false, rc: 3, .. };
    }
    if pipeline_depth < 0 || pipeline_depth > tbl.max_pipeline {
        return CapCallResult { ok: false, rc: 4, .. };
    }
    tbl.calls[(idx) & 15] += 1;
    let pid = cap_id * 1000 + tbl.calls[(idx) & 15];
    return CapCallResult { ok: true, rc: 0, iface_id: tbl.iface_ids[(idx) & 15], promise_id: pid };
}
