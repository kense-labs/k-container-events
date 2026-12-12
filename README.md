# k-container-events

K0973 · 容器事件订阅 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

从已经重组的 gRPC 数据流逐帧读取 CRI v1 ContainerEventResponse 的容器 ID、四种事件类型及正纳秒时间戳。单 ID 状态可从中途开始，识别重复、倒序和运行中直接删除，遇到缺口由调用方刷新状态。支持未压缩且不超过 1 MiB 的帧。不解析附带沙箱及容器状态正文，不负责 HTTP/2 订阅、重试或运行时启动。

## 使用与验证

在消费项目运行 `k add kense-labs/k-container-events` 和 `k lock`，然后在源码中使用 `import container_events;`。

[实现](container_events.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

五类事件号、两个时间值、两种压缩标志、两个上限和所有帧截断点。另查四种前态和后态、三类时间及两个身份，回环 TCP 测试分段、重复及关闭。未覆盖任意扩展字段、跨实例乱序和真实 containerd。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
