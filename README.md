# k-rpc-caprpc

K0468 · 对象引用调用 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

能力引用远程对象调用表（Cap-RPC）：管理有界对象能力句柄、引用计数/撤销拦截及流水线调用深度限制。

## 架构与安装

根门面 [`rpc_caprpc.k`](rpc_caprpc.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import rpc_caprpc;`：

```sh
k add kense-labs/k-rpc-caprpc --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](rpc_caprpc.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：存在/未知/已撤销能力 ID、方法编号边界及流水线深度上限组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
