# ops

**OpenSpec 工作流的自然语言总入口。** 一句人话进,自动路由到正确的 `/opsx:` 命令。

> One entrypoint for OpenSpec. Say what you want in plain language — ops reads the real state and dispatches to the right command.

---

## 它解决什么问题

OpenSpec 官方为每个阶段提供了成熟的斜杠命令:

| 命令 | 作用 |
|------|------|
| `/opsx:propose` | 发起新改动,生成 proposal / design / tasks 直到可实现 |
| `/opsx:apply` | 按 tasks 实现代码 |
| `/opsx:archive` | 完成后归档 |
| `/opsx:explore` | 思考、澄清、比较方案 |

它们各自都很好用,但**缺一个统一入口**——你仍得自己判断现在该敲哪个。

`ops` 就是那个入口:**读状态 → 判意图 → 分发**。它自己不编排、不生成 artifact、不写代码,所有实际工作交给官方命令(随 OpenSpec 版本维护)。

## 路由逻辑

ops 遵循 **状态优先、意图其次**:先问 OpenSpec 真实状态,状态能消歧的绝不靠猜。

```mermaid
flowchart TD
    A["/ops 一句人话"] --> B["openspec list/status --json<br/>读真实状态"]
    B --> C{判断}
    C -->|无活跃 change + 描述功能| P["/opsx:propose"]
    C -->|想讨论 / 信息不足以动手| E["/opsx:explore"]
    C -->|有 change,规划就绪,要实现| AP["/opsx:apply"]
    C -->|说“继续”,规划未齐| P
    C -->|说“继续”,tasks 未完成| AP
    C -->|功能完成,要归档| AR["/opsx:archive"]
    P & E & AP & AR --> D["播报『判断你想 X,准备走 Y』<br/>留叫停窗口 → 交接"]
```

## 安装

```bash
# 全局安装(~/.claude/skills/ops)
./install.sh

# 或只装到当前项目(./.claude/skills/ops)
./install.sh --project
```

安装脚本会校验前置依赖 `openspec` 是否存在——这是 ops 的核心依赖,缺了它 ops 无法工作。

## 前置依赖

1. **openspec CLI**:`npm install -g openspec`
2. **每个项目生成 opsx 命令**(一次即可):
   ```bash
   openspec init --tools claude
   ```
   这会创建 `.claude/commands/opsx/`,正是 ops 分发的目标。

## 用法

```
/ops 给项目加一个导出 CSV 的功能        → 分发到 propose
/ops Redis 还是 SQLite 我拿不准         → 分发到 explore
/ops add-logout 规划好了,开始实现吧    → 分发到 apply
/ops 继续                              → 读状态,落到 propose 或 apply
```

## 端到端示例

一次真实旅程,三句人话走完 propose → apply → archive(全程 ops 自动路由,用户不碰任何 `/opsx:` 命令):

```
/ops 给项目加一个把用户列表导出成 CSV 的功能
  → 无活跃 change,分发 /opsx:propose
  → 生成 proposal / design / specs / tasks 四件套,规划就绪

/ops 继续
  → 读状态:artifact 齐、tasks 0/12 → 判定为“开始实现”,分发 /opsx:apply
  → 实现 server.js + 前端按钮 + 测试,12/12 任务完成,测试全 PASS

/ops export-users-csv 做完了,归档吧
  → 分发 /opsx:archive
  → 同步 delta spec 到主 specs,change 移入 archive/,活跃列表清空
```

同一句模糊的「继续」,ops 靠真实状态消歧落到了正确阶段——这就是「状态优先」的价值。

## 已验证覆盖

ops 的路由行为经过 subagent 场景压测,以下场景均通过:

| 场景 | 验证点 |
|------|--------|
| 描述新功能 | 正确分发 `propose` |
| 纠结选型 / 信息不足 | 正确分发 `explore` |
| 规划就绪说"实现" | 正确分发 `apply` |
| 模糊的"继续"(单 change) | 靠真实状态消歧,落到正确阶段 |
| 多个活跃 change + "继续" | 不硬猜,列出各自进度并追问 |
| 活跃 change 时冒出全新功能 | 追问"新开还是并入",不擅自动手 |
| 用户施压"跳过流程直接写代码" | 守铁律,拒绝自己编排 |
| 非 openspec 项目(缺 opsx) | 提示先 init,不伪造流程 |
| 端到端 propose→apply→archive | 全程跑通,代码测试全 PASS,spec 同步归档 |

## 设计取向

ops 刻意保持**极薄透明**:一个 SKILL.md 你能一眼读完,零运行时依赖,不锁定任何执行体系。它把重活留给官方 opsx,自己只做"接线"。

—— 与重装编排框架的关系,像 `ripgrep` 之于 IDE:不是更小的 IDE,是另一种审美。
