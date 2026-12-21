namespace identity_consent;
import std;
import .internal.identity_consent_core;

struct ConsentLedger {
    granted_mask:   i64  = 0,
    policy_version: i64  = 0,
    expires_at:     i64  = 0,
    revoked:        bool = false,
}

struct ConsentResult {
    ok:             bool = false,
    rc:             i64  = 0,
    granted_mask:   i64  = 0,
    needs_reprompt: bool = false,
}

inline fn new_ledger() -> ConsentLedger {
    return ConsentLedger { .. };
}

inline fn consent_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_scope_or_policy_version"; }
    if rc == 2 { return "consent_revoked_or_expired"; }
    if rc == 3 { return "consent_reprompt_required"; }
    return "unknown_consent_error";
}

inline fn save_consent(
    rec:        ConsentLedger&,
    scope_mask: i64,
    policy_ver: i64,
    now_sec:    i64,
    ttl_sec:    i64,
) -> ConsentResult {
    if !identity_consent_core::valid_mask(scope_mask) || policy_ver < 1 || ttl_sec <= 0 || now_sec < 0 {
        return ConsentResult { ok: false, rc: 1, granted_mask: rec.granted_mask, .. };
    }
    rec.granted_mask = scope_mask;
    rec.policy_version = policy_ver;
    rec.expires_at = now_sec + ttl_sec;
    rec.revoked = false;
    return ConsentResult { ok: true, rc: 0, granted_mask: rec.granted_mask, needs_reprompt: false };
}

inline fn check_consent(
    rec:          ConsentLedger,
    want_mask:    i64,
    required_ver: i64,
    now_sec:      i64,
) -> ConsentResult {
    if !identity_consent_core::valid_mask(want_mask) || required_ver < 1 {
        return ConsentResult { ok: false, rc: 1, granted_mask: rec.granted_mask, .. };
    }
    if rec.revoked || now_sec >= rec.expires_at {
        return ConsentResult { ok: false, rc: 2, granted_mask: rec.granted_mask, needs_reprompt: true };
    }
    if rec.policy_version < required_ver || (rec.granted_mask & want_mask) != want_mask {
        return ConsentResult { ok: false, rc: 3, granted_mask: rec.granted_mask, needs_reprompt: true };
    }
    return ConsentResult { ok: true, rc: 0, granted_mask: rec.granted_mask, needs_reprompt: false };
}
