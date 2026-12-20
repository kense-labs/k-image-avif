import std;
import image_avif from "..";

fn main() {
    let raw = image_avif::build_avif_fixture("avif", 128, 72, 10, 3);
    let r = image_avif::decode_avif(raw[..]);
    assert(r.ok && r.rc == 0 && r.width == 128 && r.height == 72 && r.bit_depth == 10 && !r.is_sequence);

    let bad = image_avif::build_avif_fixture("avif", 128, 72, 16, 3);
    let e = image_avif::decode_avif(bad[..]);
    assert(!e.ok && e.rc == 4);
    assert(image_avif::avif_diagnostic(e.rc) == "unsupported_bit_depth_or_channels");

    let seq = image_avif::build_avif_fixture("avis", 64, 64, 8, 4);
    let r2 = image_avif::decode_avif(seq[..]);
    assert(r2.ok && r2.is_sequence && r2.channels == 4);
    print("E2E OK");
}
