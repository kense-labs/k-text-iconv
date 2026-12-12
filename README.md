# k-text-iconv

K0028 · 传统字符集转换 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

GB2312 与 ISO-8859-1 分别双向转换 UTF-8，记录每个输入标量的原始字节起点。非法序列或不可映射标量返回首个错误起点，不追加。GB2312 映射表由 CPython 标准编解码器离线枚举生成，运行和测试只依赖 K。不含 GBK、GB18030、规范化或替换模式。

## 使用与验证

在消费项目运行 `k add kense-labs/k-text-iconv` 和 `k lock`，然后在源码中使用 `import text_iconv;`。

[实现](text_iconv.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

四种已知字符与八种正常或异常第二片段、ASCII 前缀长度 0–3 组合，独立检查文本、偏移和失败保留。端到端另检查全部双字节位置中的 7445 个可映射项往返、Latin-1、组合标记和多字节截断。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
