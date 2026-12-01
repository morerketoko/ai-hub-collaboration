# NEXUS World Model Lab

一个纯本地的二维部分可观测世界实验室，用同一地图、seed、5 × 5 视野和步数上限比较三种 Agent：

- Reactive：只使用当前 observation，不保留地图、访问计数或障碍转移模型。
- Memory：把实际观察写入持久地图，在已知通路上规划，并探索 frontier。
- Predictive：在 Memory 基础上，从连续观察学习障碍转移，预测 1-4 步占用并调整规划。

这是教学用 toy model / model-based planning 演示，不是神经世界模型，也不代表通用 AI、真实认知机制或可外推的实验结论。

## 本地运行

无需安装依赖或访问网络。在仓库根目录运行：

```powershell
python -m http.server 8000 --directory .ai/tasks/NEXUS-WML-20261202-01/prototype
```

然后打开 `http://127.0.0.1:8000/`。也可以使用任意本地静态文件服务器；ES modules 通常不能通过 `file://` 正常加载。

## 使用

1. 选择场景、seed 和 Agent。
2. 使用“单步”或“播放”推进，随时“重置”。
3. 查看 5 × 5 局部观察、Agent 信念地图、计划、预测、事件日志与指标。
4. 勾选“观察者全图”查看评估器真值；该展示不会进入 Agent 输入。
5. 运行“批量对照”，页面会在当前场景重放从所选 seed 开始的 5 个连续 seed，并让三个 Agent 使用同一集合。
6. 批量完成后导出 JSON 或 CSV。文件只保存在本地，不上传、不写入 localStorage。

键盘快捷键：`S` 单步、`Space` 播放/暂停、`R` 重置、`B` 批量对照。

## 场景

| ID | 名称 | 用途 |
| --- | --- | --- |
| `hidden-detour` | A · 隐藏墙体 | 观察记忆如何保留绕行结果 |
| `crossing-gate` | B · 通道穿越 | 观察动态障碍横穿主通路 |
| `risk-choice` | C · 风险路线 | 比较安全绕行与较短高风险路线 |
| `prediction-junction` | D · 预测岔口 | 观察在线转移样本是否改变下一步动作 |

seed 决定动态障碍初始相位与确定性平局，不改变固定地图。

## 信息隔离

- 三个 Agent 每回合接收同样的 5 × 5 observation 和公开终点坐标。
- observation 外的格子保持 unknown。
- Reactive 不保留跨回合状态。
- Memory 只更新观察到的格子。
- Predictive 只把连续两回合都真实观察到的障碍位置记为 transition 样本。
- 评估器真值只用于绘制观察者视图和计算指标，不注入 Agent。

## 验证

在原型目录运行：

```powershell
node --test
```

测试使用 Node 内置 test/assert，不需要包管理器。验收记录见 `REPORT.md` 和 `validation.log`。

## 目录

```text
prototype/
  index.html
  styles.css
  src/
  tests/
```

浏览器端没有第三方依赖、CDN、远程字体、遥测或付费 API。
