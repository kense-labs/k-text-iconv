# k-text-iconv

K0028 · 传统字符集转换 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

GB2312 与 ISO-8859-1 分别双向转换 UTF-8，记录每个输入标量的原始字节起点。非法序列或不可映射标量返回首个错误起点，不追加。GB2312 映射表由 CPython 标准编解码器离线枚举生成，运行和测试只依赖 K。不含 GBK、GB18030、规范化或替换模式。

## 架构与安装

根门面 [`text_iconv.k`](text_iconv.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import text_iconv;`：

```sh
k add kense-labs/k-text-iconv --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](text_iconv.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：四种已知字符与八种正常或异常第二片段、ASCII 前缀长度 0–3 组合，独立检查文本、偏移和失败保留。端到端另检查全部双字节位置中的 7445 个可映射项往返、Latin-1、组合标记和多字节截断。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
