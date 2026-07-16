# ops

**OpenSpec 工作流的自然语言总入口。** 你只需描述想做什么——不需要记住 ops 的存在,也不需要知道 /opsx 那四个命令。ops 读取项目状态、自动判断该走哪步,把重活交给官方 /opsx: 命令。

> One entrypoint for OpenSpec. Just say what you want — ops handles the rest.

---

## 它解决什么

OpenSpec 官方提供了四个成熟的斜杠命令:

| 命令 | 作用 |
|------|------|
| `/opsx:propose` | 发起新改动,生成 proposal / design / tasks |
| `/opsx:apply`   | 按 tasks 实现代码 |
| `/opsx:archive` | 完成后归档 |
| `/opsx:explore` | 思考、澄清、比较方案 |

但它们有**三个缺口**:① 你得自己判断该敲哪个;② 你得记住 /opsx 存在;③ 你得主动敲斜杠命令。

ops 把这三个缺口全补了:

1. **自动判断阶段** — 读 `openspec list/status --json` 真实状态,自动决策
2. **主动感知** — 你说"加个导出功能",ops 判断是新功能,直接走 propose,全程不提 `/ops` 这个名字
3. **单入口免记忆** — 愿意敲 `/ops` 也行,不敲也行,结果一样

ops 自己不编排、不生成 artifact、不写代码。所有实际工作交给官方 /opsx: 命令,零自造状态。

## 路由逻辑

ops 遵循 **状态优先、意图其次**:先问 OpenSpec 真实状态,状态能消歧的绝不靠猜。触发方式有三条路径:

```mermaid
flowchart TD
    A1[“/ops 显式调用”] --> B[“openspec list/status --json<br/>读真实状态”]
    A2[“裸敲 /ops 无参数”] --> B
    A3[“描述功能需求<br/>(主动感知)”] --> C{判断复杂度}
    C -->|明显新功能/改动| B
    C -->|一行小改/纯提问| D[“直接处理,不提 ops”]
    C -->|意图模糊| E[“追问一句具体意图”]
    B --> F{状态 + 意图}
    F -->|无活跃 change + 描述功能| P[“/opsx:propose”]
    F -->|讨论 / 信息不足以动手| EX[“/opsx:explore”]
    F -->|规划就绪,要实现| AP[“/opsx:apply”]
    F -->|说”继续”,规划未齐| P
    F -->|说”继续”,tasks 未完成| AP
    F -->|功能完成,归档| AR[“/opsx:archive”]
    P & EX & AP & AR --> G[“播报 → 交接”]
```

## 安装

```bash
# 全局安装(~/.claude/skills/ops)
./install.sh

# 或只装到当前项目(./.claude/skills/ops)
./install.sh --project
```

一步完成:自动检测并安装 openspec CLI(如果没装),复制 skill 文件。

## 前置依赖

安装后**无需手动操作**。ops 在每个项目首次使用时,会自动检测并跑 `openspec init --tools claude`,生成 opsx 命令。全程用户不感知。

如果需要手动控制:`openspec init --tools claude`。

## 用法

**显式调用(知道 /ops 时):**
```
/ops                              → 裸调,展示项目状态面板
/ops 给项目加一个导出 CSV 的功能  → 分发到 propose
/ops Redis 还是 SQLite 我拿不准   → 分发到 explore
/ops 继续                         → 读状态,落到 propose 或 apply
```

**主动感知(不知道 /ops 时):**
```
“加一个导出 CSV 的功能”            → ops 判断是新功能,直接走 propose,不等确认
“这个变量名改一下”                 → ops 判断是一行小改,直接执行,不提流程
“登录模块越来越乱了”               → ops 判断意图模糊,追问”是想重构还是排查bug?”
```

可见大多数时候你不需要知道 `/ops` 存在。

## 端到端示例

一次真实旅程,三种方式混用(全程 ops 自动路由,用户不碰任何 `/opsx:` 命令):

```
“给项目加一个把用户列表导出成 CSV 的功能”
  → ops 主动感知,判断是新功能 → 无活跃 change,分发 /opsx:propose
  → 生成 proposal / design / specs / tasks 四件套,规划就绪

/ops 继续
  → 读状态:artifact 齐、tasks 0/12 → 判定为”开始实现”,分发 /opsx:apply
  → 实现 server.js + 前端按钮 + 测试,12/12 任务完成,测试全 PASS

“CSV 导出做完了,归档吧”
  → ops 主动感知,判断功能已完成 → 分发 /opsx:archive
  → 同步 delta spec 到主 specs,change 移入 archive/,活跃列表清空
```

同一句模糊的「继续」,ops 靠真实状态消歧落到了正确阶段。全程用户没有触碰任何一个 `/opsx:` 命令,甚至不需要知道它们存在。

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
