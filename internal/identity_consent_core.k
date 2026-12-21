namespace identity_consent_core;
import std;

inline fn valid_mask(m: i64) -> bool {
    return m > 0 && m <= 255;
}
