import std;
import text_iconv from "..";
fn main() {
    let src = "K中文"; let encoded = "K\xd6\xd0\xce\xc4";
    var bytes = str(""); var ids: i64[>..] = [];
    assert(text_iconv::transcode(src, "GB2312", true, bytes, ids) == -1 && bytes[..] == encoded && ids[2] == 4);
    var out = str(""); var map: i64[>..] = [];
    assert(text_iconv::transcode(bytes, "GB2312", false, out, map) == -1 && out[..] == src && map[2] == 3);
    assert(text_iconv::transcode("K\xd6", "GB2312", false, out, map) == 1 && map.len == 3);
    assert(text_iconv::transcode("Á\xff", "GB2312", true, bytes, ids) == 1 && bytes[..] == encoded);
    assert(text_iconv::transcode("中\xe4\xb8", "GB2312", true, bytes, ids) == 3 && ids.len == 3);
    assert(text_iconv::transcode("", "GB2312", false, out, map) == -1 && out[..] == src);
    assert(text_iconv::iconv_diagnostic(text_iconv::transcode("x", "unknown", true, bytes, ids)) == "unknown encoding");
    var latin = str(""); var offsets: i64[>..] = [];
    assert(text_iconv::transcode("café", "ISO-8859-1", true, latin, offsets) == -1 && latin[..] == "caf\xe9");

    assert(text_iconv::is_supported("GB2312") && text_iconv::is_supported("ISO-8859-1") && !text_iconv::is_supported("UTF-32"));
    var e2 = str(""); assert(text_iconv::encode_charset(src, "GB2312", e2) == -1 && e2[..] == encoded);
    var d2 = str(""); assert(text_iconv::decode_charset(encoded, "GB2312", d2) == -1 && d2[..] == src);
    assert(text_iconv::can_encode(src, "GB2312") && !text_iconv::can_encode("😀", "GB2312") && text_iconv::can_encode("café", "ISO-8859-1"));

    var count = 0;
    for i in 87 { for j in 94 {
        var pair: u8[2] = [(161 + i) as u8, (161 + j) as u8];
        var txt = str(""); var where: i64[>..] = [];
        if text_iconv::transcode(pair[..], "GB2312", false, txt, where) == -1 {
            var raw = str(""); assert(text_iconv::transcode(txt, "GB2312", true, raw, where) == -1 && raw[..] == pair[..]); count += 1;
        }
    } }
    var u4 = str(""); var o4: i64[>..] = []; assert(text_iconv::transcode("😀", "ISO-8859-1", true, u4, o4) != -1);
    assert(count == 7445); print("E2E OK");
}
