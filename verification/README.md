# 有限域契约验证

- 实现提交 `be10d9bcc3fd9124f30f9b72785506350db0583b`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为GB2312 与 ISO-8859-1 分别双向转换 UTF-8，记录每个输入标量的原始字节起点。非法序列或不可映射标量返回首个错误起点，不追加。GB2312 映射表由 CPython 标准编解码器离线枚举生成，运行和测试只依赖 K。不含 GBK、GB18030、规范化或替换模式。
- [独立判据及枚举](model.k) 生成 128 个观察值，期望为真的有 64 个，为假的有 64 个。
- 输入边界为四种已知字符与八种正常或异常第二片段、ASCII 前缀长度 0–3 组合，独立检查文本、偏移和失败保留。端到端另检查全部双字节位置中的 7445 个可映射项往返、Latin-1、组合标记和多字节截断。
- 契约文件 SHA-256 为 `36aa223356b5e9b8281b78846fcfaad16af198763c9abee30e2c6e75adfbab21`。

## 结果

```text
states: 255 generated, 128 distinct, 0 left on queue, depth 2
actions (times enabled): Done=127 Evaluate=127
VERDICT: PASS
states: 257 generated, 129 distinct, 0 left on queue, depth 2
actions (times enabled): Done=128 Evaluate=128
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `trail < 161` 改为 `trail <= 161` 后，第 12 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
