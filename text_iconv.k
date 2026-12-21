namespace text_iconv;
import std;
import .internal.gb;
import .internal.text_utf8;
inline fn iconv_diagnostic(rc: i64) -> const u8[:] {
    if rc == -1 { return "ok"; } if rc == -2 { return "unknown encoding"; } return "invalid or unmappable sequence";
}
inline fn find_gb(cp: i64) -> i64 {
    var low = 0; var high = gb::ordered.len;
    while low < high {
        let mid = (low + high) >> 1;
        let index = if mid >= 0 && mid < gb::ordered.len { gb::ordered[mid] } else { -1 };
        let v = if index >= 0 && index < gb::codepoints.len { gb::codepoints[index] } else { -1 };
        if v == cp { return index; } if v < cp { low = mid + 1; } else { high = mid; }
    }
    return -1;
}
inline fn transcode(src: const u8[:], charset: const u8[:], encode: bool, out: u8[>..]&, origins: i64[>..]&) -> i64 {
    let chinese = charset == "GB2312"; if !chinese && charset != "ISO-8859-1" { return -2; }
    var pos = 0; var bytes = str(""); var map: i64[>..] = [];
    if encode {
        var d = text_utf8::Decoder { .. }; var first = -1;
        if !text_utf8::feed(d, src) || !text_utf8::finish(d) { first = text_utf8::offset(d); }
        let stop = if first < 0 { src.len } else { if first <= src.len { first } else { src.len } };
        let view = if stop >= 0 && stop <= src.len { src[0..stop] } else { src[0..0] };
        each_utf8(view) { cp =>
            if first < 0 || pos < first {
                map.push(pos);
                if cp < 128 || (!chinese && cp < 256) { bytes.push(cp as u8); }
                else if chinese { let index = find_gb(cp); if index < 0 { first = pos; } else { bytes.push((161 + index / 94) as u8); bytes.push((161 + index % 94) as u8); } }
                else { first = pos; }
            }
            pos += if cp < 128 { 1 } else { if cp < 2048 { 2 } else { if cp < 65536 { 3 } else { 4 } } };
        }
        if first >= 0 { return first; }
    } else {
        while pos < src.len {
            let v: i64 = src[pos]; map.push(pos);
            if v < 128 || !chinese { push_utf8(bytes, v); pos += 1; continue; }
            if v < 161 || v > 247 || pos + 1 >= src.len { return pos; }
            let trail: i64 = src[pos + 1]; if trail < 161 || trail > 254 { return pos; }
            let gidx = (v - 161) * 94 + trail - 161;
            let cp = if gidx >= 0 && gidx < gb::codepoints.len { gb::codepoints[gidx] } else { 0 };
            if cp == 0 { return pos; }
            push_utf8(bytes, cp); pos += 2;
        }
    }
    out.append(bytes); origins.append(map); return -1;
}
