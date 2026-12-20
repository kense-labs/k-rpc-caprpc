# 有限域契约验证

- 实现提交 `a151c7196039e4b5a7076fb804f55ba9fc45b2f5`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为能力引用远程对象调用表（Cap-RPC）：管理有界对象能力句柄、引用计数/撤销拦截及流水线调用深度限制。
- [独立判据及枚举](model.k) 生成 30 个观察值，期望为真的有 6 个，为假的有 24 个。
- 输入边界为存在/未知/已撤销能力 ID、方法编号边界及流水线深度上限组合。
- 契约文件 SHA-256 为 `4ff9dd281af3a183c8302acd27f4d7d76f9cc329ca28d9d63d8f8642d7fb16bf`。

## 结果

```text
states: 59 generated, 30 distinct, 0 left on queue, depth 2
actions (times enabled): Done=29 Evaluate=29
VERDICT: PASS
states: 61 generated, 31 distinct, 0 left on queue, depth 2
actions (times enabled): Done=30 Evaluate=30
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `pipeline_depth > tbl.max_pipeline` 改为 `pipeline_depth >= tbl.max_pipeline` 后，第 21 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
