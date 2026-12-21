namespace image_avif;

import std;
import .internal.image_avif_core;

struct AvifInfo {
    ok:          bool = false,
    rc:          i64  = 0,
    width:       i64  = 0,
    height:      i64  = 0,
    bit_depth:   i64  = 0,
    channels:    i64  = 0,
    is_sequence: bool = false,
}

inline fn avif_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_ftyp_brand"; }
    if rc == 2 { return "malformed_isobmff_box"; }
    if rc == 3 { return "invalid_dimensions"; }
    if rc == 4 { return "unsupported_bit_depth_or_channels"; }
    return "unknown_error";
}

inline fn build_avif_fixture(brand: const u8[:], width: i64, height: i64, depth: i64, channels: i64) -> u8[>..] {
    return image_avif_core::build_avif(brand, width, height, depth, channels);
}

inline fn decode_avif(data: const u8[:]) -> AvifInfo {
    var pos: i64 = 0;
    var has_brand = false;
    var is_seq = false;
    var width:     i64 = 0;
    var height:    i64 = 0;
    var bit_depth: i64 = 0;
    var channels:  i64 = 0;

    while pos + 8 <= data.len {
        let box_sz = image_avif_core::u32_be(data, pos);
        if box_sz < 8 || pos + box_sz > data.len {
            return AvifInfo { ok: false, rc: 2, .. };
        }
        if image_avif_core::eq4(data, pos + 4, "ftyp") && box_sz >= 12 {
            if image_avif_core::eq4(data, pos + 8, "avif") {
                has_brand = true;
                is_seq = false;
            } else if image_avif_core::eq4(data, pos + 8, "avis") {
                has_brand = true;
                is_seq = true;
            }
        } else if image_avif_core::eq4(data, pos + 4, "ispe") && box_sz >= 20 {
            width = image_avif_core::u32_be(data, pos + 12);
            height = image_avif_core::u32_be(data, pos + 16);
        } else if image_avif_core::eq4(data, pos + 4, "pixi") && box_sz >= 14 {
            let p12 = pos + 12;
            let p13 = pos + 13;
            channels = (if p12 >= 0 && p12 < data.len { data[p12] } else { 0 }) as i64;
            bit_depth = (if p13 >= 0 && p13 < data.len { data[p13] } else { 0 }) as i64;
        }
        pos += box_sz;
    }

    if !has_brand {
        return AvifInfo { ok: false, rc: 1, .. };
    }
    if width <= 0 || height <= 0 || width > 16384 || height > 16384 {
        return AvifInfo { ok: false, rc: 3, .. };
    }
    if !image_avif_core::valid_bit_depth(bit_depth) || channels < 1 || channels > 4 {
        return AvifInfo { ok: false, rc: 4, .. };
    }
    return AvifInfo {
        ok:          true,
        rc:          0,
        width:       width,
        height:      height,
        bit_depth:   bit_depth,
        channels:    channels,
        is_sequence: is_seq,
    };
}
