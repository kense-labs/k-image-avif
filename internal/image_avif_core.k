namespace image_avif_core;

import std;

inline fn u32_be(b: const u8[:], off: i64) -> i64 {
    let i0 = off; let i1 = off + 1; let i2 = off + 2; let i3 = off + 3; let b0: i64 = if i0 >= 0 && i0 < b.len { b[i0] } else { 0 }; let b1: i64 = if i1 >= 0 && i1 < b.len { b[i1] } else { 0 }; let b2: i64 = if i2 >= 0 && i2 < b.len { b[i2] } else { 0 }; let b3: i64 = if i3 >= 0 && i3 < b.len { b[i3] } else { 0 }; return (b0 << 24) | (b1 << 16) | (b2 << 8) | b3;
}

inline fn push_u32_be(out: u8[>..]&, v: i64) {
    out.push(((v >> 24) & 255) as u8);
    out.push(((v >> 16) & 255) as u8);
    out.push(((v >> 8) & 255) as u8);
    out.push((v & 255) as u8);
}

inline fn eq4(b: const u8[:], off: i64, s: const u8[:]) -> bool {
    let o1 = off + 1; let o2 = off + 2; let o3 = off + 3; return off >= 0 && off < b.len && o1 >= 0 && o1 < b.len && o2 >= 0 && o2 < b.len && o3 >= 0 && o3 < b.len && s.len >= 4 && b[off] == s[0] && b[o1] == s[1] && b[o2] == s[2] && b[o3] == s[3];
}

inline fn valid_bit_depth(d: i64) -> bool {
    return d == 8 || d == 10 || d == 12;
}

inline fn build_avif(brand: const u8[:], width: i64, height: i64, depth: i64, channels: i64) -> u8[>..] {
    var out: u8[>..] = [];
    push_u32_be(out, 16);
    out.append("ftyp");
    out.append(brand);
    push_u32_be(out, 0);
    push_u32_be(out, 20);
    out.append("ispe");
    push_u32_be(out, 0);
    push_u32_be(out, width);
    push_u32_be(out, height);
    push_u32_be(out, 14);
    out.append("pixi");
    push_u32_be(out, 0);
    out.push((channels % 256) as u8);
    out.push((depth % 256) as u8);
    return out;
}
