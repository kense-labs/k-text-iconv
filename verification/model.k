import std;
import text_iconv from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let codes = ["K", "\xd6\xd0", "\xce\xc4", "\xa1\xa1", "\xa1", "\xff", "\xa1\x20", "\xaa\xa1"];
    let expected = ["K", "中", "文", "　"];
    var k = 0;
    for first in 4 { for next in 8 { for prefix in 4 {
        let head = "abc"[0..prefix]; let data = str(head, codes[first], codes[next]); var out = str("!"); var ids: i64[>..] = [];
        let rc = text_iconv::transcode(data, "GB2312", false, out, ids);
        let want = next < 4; var ok = out[..] == "!" && ids.len == 0 && rc == prefix + codes[first].len;
        if want { let answer = str("!", head, expected[first], expected[next]); ok = out[..] == answer[..] && ids.len == prefix + 2 && ids[prefix] == prefix && ids[prefix + 1] == prefix + codes[first].len; }
        law(k, want, rc == -1, ok); k += 1;
    } } }
    law(k, true, text_iconv::is_supported("GB2312"), !text_iconv::is_supported("UTF-32") && text_iconv::can_encode("K中文", "GB2312"));
}
