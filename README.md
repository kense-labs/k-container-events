# k-container-events

K0973 · 容器事件订阅 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

从已经重组的 gRPC 数据流逐帧读取 CRI v1 ContainerEventResponse 的容器 ID、四种事件类型及正纳秒时间戳。单 ID 状态可从中途开始，识别重复、倒序和运行中直接删除，遇到缺口由调用方刷新状态。支持未压缩且不超过 1 MiB 的帧。不解析附带沙箱及容器状态正文，不负责 HTTP/2 订阅、重试或运行时启动。

## 架构与安装

根门面 [`container_events.k`](container_events.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import container_events;`：

```sh
k add kense-labs/k-container-events --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](container_events.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：五类事件号、两个时间值、两种压缩标志、两个上限和所有帧截断点。另查四种前态和后态、三类时间及两个身份，回环 TCP 测试分段、重复及关闭。未覆盖任意扩展字段、跨实例乱序和真实 containerd。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
