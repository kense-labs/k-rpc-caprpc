import std;
import rpc_caprpc from "..";

fn main() {
    // 01: export capability and invoke method within pipeline budget
    var tbl = rpc_caprpc::new_table(3);
    assert(rpc_caprpc::export_cap(tbl, 7, 42));
    let r1 = rpc_caprpc::call_object(tbl, 7, 1, 3);
    assert(r1.ok && r1.iface_id == 42 && r1.promise_id == 7001);

    // 02: diagnostics for unknown, pipeline breach, bad method, released
    let e1 = rpc_caprpc::call_object(tbl, 99, 1, 0);
    assert(!e1.ok && e1.rc == 1 && rpc_caprpc::caprpc_diagnostic(e1.rc) == "capability_not_found");
    let e2 = rpc_caprpc::call_object(tbl, 7, 1, 4);
    assert(!e2.ok && e2.rc == 4 && rpc_caprpc::caprpc_diagnostic(e2.rc) == "pipeline_depth_exceeded");
    let e3 = rpc_caprpc::call_object(tbl, 7, -1, 0);
    assert(!e3.ok && e3.rc == 3 && rpc_caprpc::caprpc_diagnostic(e3.rc) == "invalid_method_id");
    assert(rpc_caprpc::release_cap(tbl, 7));
    let e4 = rpc_caprpc::call_object(tbl, 7, 1, 0);
    assert(!e4.ok && e4.rc == 2 && rpc_caprpc::caprpc_diagnostic(e4.rc) == "capability_released_or_revoked");

    // 03: isolated replay
    var tbl2 = rpc_caprpc::new_table(2);
    assert(rpc_caprpc::export_cap(tbl2, 1, 10));
    assert(rpc_caprpc::call_object(tbl2, 1, 0, 2).ok);
    // diagnostic coverage
    assert(rpc_caprpc::caprpc_diagnostic(0) == "ok");
    assert(rpc_caprpc::caprpc_diagnostic(1) == "capability_not_found");
    assert(rpc_caprpc::caprpc_diagnostic(2) == "capability_released_or_revoked");
    assert(rpc_caprpc::caprpc_diagnostic(3) == "invalid_method_id");
    assert(rpc_caprpc::caprpc_diagnostic(4) == "pipeline_depth_exceeded");
    assert(rpc_caprpc::caprpc_diagnostic(99) == "unknown_caprpc_error");
    assert(rpc_caprpc::caprpc_diagnostic(-1) == "unknown_caprpc_error");
    print("E2E OK");
}
