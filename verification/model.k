import std;
import image_avif from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let depths: i64[4] = [8, 10, 12, 16];
    let chs:    i64[2] = [0, 3];
    for bi in 0..2 {
        for di in 0..4 {
            for ci in 0..2 {
                for wi in 0..2 {
                    let brand = if bi == 0 { "avif" } else { "mp42" };
                    let w: i64 = if wi == 0 { 0 } else { 64 };
                    let d = depths[di];
                    let c = chs[ci];
                    let buf = image_avif::build_avif_fixture(brand, w, 32, d, c);
                    let res = image_avif::decode_avif(buf[..]);
                    let exp = (bi == 0) && (w > 0) && (d == 8 || d == 10 || d == 12) && (c >= 1 && c <= 4);
                    let post = if exp {
                        res.rc == 0 && res.width == w && res.bit_depth == d && res.channels == c
                    } else {
                        res.rc > 0 && res.bit_depth == 0
                    };
                    law(idx, exp, res.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
