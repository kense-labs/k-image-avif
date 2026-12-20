namespace image_avif_core;

import std;

fn u32_be(b: const u8[:], off: i64) -> i64 {
    return (b[off] as i64) * 16777216 + (b[off + 1] as i64) * 65536 + (b[off + 2] as i64) * 256 + (b[off + 3] as i64);
}

fn push_u32_be(out: u8[>..]&, v: i64) {
    out.push(((v / 16777216) % 256) as u8);
    out.push(((v / 65536) % 256) as u8);
    out.push(((v / 256) % 256) as u8);
    out.push((v % 256) as u8);
}

fn eq4(b: const u8[:], off: i64, s: const u8[:]) -> bool {
    return b[off] == s[0] && b[off + 1] == s[1] && b[off + 2] == s[2] && b[off + 3] == s[3];
}

fn valid_bit_depth(d: i64) -> bool {
    return d == 8 || d == 10 || d == 12;
}

fn build_avif(brand: const u8[:], width: i64, height: i64, depth: i64, channels: i64) -> u8[>..] {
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
