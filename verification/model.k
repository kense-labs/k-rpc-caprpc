import std;
import rpc_caprpc from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for alive_i in 2 {
        for depth in 5 {
            for mid in 3 {
                var tbl = rpc_caprpc::new_table(2);
                assert(rpc_caprpc::export_cap(tbl, 5, 100));
                if alive_i == 0 { assert(rpc_caprpc::release_cap(tbl, 5)); }
                let m = if mid == 2 { 256 } else { mid };
                let r = rpc_caprpc::call_object(tbl, 5, m, depth);
                let exp = alive_i == 1 && m <= 255 && depth <= 2;
                let post = if exp {
                    r.rc == 0 && r.iface_id == 100 && r.promise_id == 5001
                } else {
                    r.rc != 0 && r.promise_id == 0
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
