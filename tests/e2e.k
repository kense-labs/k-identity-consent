import std;
import identity_consent from "..";

fn main() {
    // 01: save consent (mask=0b111=7, ver=2) and verify subset check
    var rec = identity_consent::new_ledger();
    let s1 = identity_consent::save_consent(rec, 7, 2, 100, 300);
    assert(s1.ok && s1.granted_mask == 7);
    let c1 = identity_consent::check_consent(rec, 3, 2, 200);
    assert(c1.ok && !c1.needs_reprompt);

    // 02: diagnostics for policy version bump, missing scope, expired, bad save
    let e1 = identity_consent::check_consent(rec, 3, 3, 200);
    assert(!e1.ok && e1.rc == 3 && e1.needs_reprompt && identity_consent::consent_diagnostic(e1.rc) == "consent_reprompt_required");
    let e2 = identity_consent::check_consent(rec, 8, 2, 200);
    assert(!e2.ok && e2.rc == 3);
    let e3 = identity_consent::check_consent(rec, 3, 2, 400);
    assert(!e3.ok && e3.rc == 2 && identity_consent::consent_diagnostic(e3.rc) == "consent_revoked_or_expired");
    let e4 = identity_consent::save_consent(rec, 0, 2, 100, 300);
    assert(!e4.ok && e4.rc == 1 && identity_consent::consent_diagnostic(e4.rc) == "invalid_scope_or_policy_version");

    // 03: re-save upgrades policy version cleanly
    let s2 = identity_consent::save_consent(rec, 15, 3, 400, 300);
    assert(s2.ok && identity_consent::check_consent(rec, 8, 3, 500).ok);
    // diagnostic coverage
    assert(identity_consent::consent_diagnostic(0) == "ok");
    assert(identity_consent::consent_diagnostic(1) == "invalid_scope_or_policy_version");
    assert(identity_consent::consent_diagnostic(2) == "consent_revoked_or_expired");
    assert(identity_consent::consent_diagnostic(3) == "consent_reprompt_required");
    assert(identity_consent::consent_diagnostic(99) == "unknown_consent_error");
    assert(identity_consent::consent_diagnostic(-1) == "unknown_consent_error");
    // edge coverage
    let e5 = identity_consent::check_consent(rec, 0, 2, 200);
    assert(!e5.ok && e5.rc == 1);
    print("E2E OK");
}
