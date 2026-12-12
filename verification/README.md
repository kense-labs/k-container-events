# 有限域契约验证

- 实现提交 `f12010a119a8d0c896c5f75573a9625fa76b77bf`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为从已经重组的 gRPC 数据流逐帧读取 CRI v1 ContainerEventResponse 的容器 ID、四种事件类型及正纳秒时间戳。单 ID 状态可从中途开始，识别重复、倒序和运行中直接删除，遇到缺口由调用方刷新状态。支持未压缩且不超过 1 MiB 的帧。不解析附带沙箱及容器状态正文，不负责 HTTP/2 订阅、重试或运行时启动。
- [独立判据及枚举](model.k) 生成 616 个观察值，期望为真的有 18 个，为假的有 598 个。
- 输入边界为五类事件号、两个时间值、两种压缩标志、两个上限和所有帧截断点。另查四种前态和后态、三类时间及两个身份，回环 TCP 测试分段、重复及关闭。未覆盖任意扩展字段、跨实例乱序和真实 containerd。
- 契约文件 SHA-256 为 `056a0f456d11beb2d8a2172f837db2f8fe631d9e8947310f5f01842d99fa129c`。

## 结果

```text
states: 1231 generated, 616 distinct, 0 left on queue, depth 2
actions (times enabled): Done=615 Evaluate=615
VERDICT: PASS
states: 1233 generated, 617 distinct, 0 left on queue, depth 2
actions (times enabled): Done=616 Evaluate=616
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `size > limit` 改为 `size >= limit` 后，第 18 号观察值出现反例。预期 0，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
