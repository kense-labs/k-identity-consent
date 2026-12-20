import std;
import identity_consent from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let req_vers = [1, 2, 3];
    let want_masks = [1, 3, 4];
    let nows = [200, 400];
    for rvi in 3 {
        for wmi in 3 {
            for ni in 2 {
                for rev in 2 {
                    var rec = identity_consent::new_ledger();
                    assert(identity_consent::save_consent(rec, 3, 2, 100, 300).ok);
                    rec.revoked = rev == 1;
                    let r = identity_consent::check_consent(rec, want_masks[wmi], req_vers[rvi], nows[ni]);
                    let exp = rev == 0 && nows[ni] < 400 && 2 >= req_vers[rvi] && ((3 & want_masks[wmi]) == want_masks[wmi]);
                    let post = if exp {
                        r.rc == 0 && !r.needs_reprompt
                    } else {
                        r.rc != 0 && r.needs_reprompt
                    };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
