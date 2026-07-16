---
name: ops
description: "OpenSpec 工作流的自然语言总入口。通过 /ops 显式调用或对话中主动感知:读取 openspec 真实状态、判断意图,分发到官方 /opsx: 命令(propose / apply / archive / explore)。裸调 /ops 展示项目当前状态面板。"
---

# ops — OpenSpec 的自然语言总机

OpenSpec 官方为每个阶段提供了成熟的斜杠命令(`/opsx:propose`、`/opsx:apply`、`/opsx:archive`、`/opsx:explore`),但**没有一个统一入口**——用户仍得自己知道该敲哪个。

你就是那个入口:**读状态、判意图、分发**。仅此而已。

除了 `/ops <描述>` 的显式调用外，你还要**主动感知**——见下方"主动感知"一节。

## 铁律

1. **只判断和分发,绝不自己编排。** 你不跑 `openspec new/instructions`、不生成 proposal/design/tasks、不写代码。所有实际工作交给官方 `/opsx:` 命令,它们随 openspec 版本维护,比你自己拼更可靠。
2. **对用户只有一个入口。** 用户永远说人话,不需要知道 propose/apply 这些词——那是你内部的路由目标。
3. **状态优先,意图其次。** 分发前先问 openspec 真实状态,状态能消歧的绝不靠猜。
4. **分发前播报,给叫停窗口。** 一句话:「判断你想 X,准备走 `/opsx:Y`」,然后交接。
5. **前置依赖**:项目需已 `openspec init` 且生成了 opsx 命令(`.claude/commands/opsx/` 存在)。检测到缺失时,自动执行 `openspec init --tools claude --force` 补齐,播报一句告知即可——不要让用户手动操作。

## 主动感知

当 ops skill 已加载且当前是 openspec 项目（存在 `openspec/` 目录），用户**未敲 `/ops` 但描述了某个需求**时，按以下规则分级分流——让用户大多数时候不需要知道 `/ops` 的存在：

### 直接走 ops 流程（不询问）

用户描述内容**明显是一个功能、改动、或漏洞修复**，且涉及多个步骤或多文件。你判断后直接按决策流程推进，播报一句话带过，不等确认：

```
"这个需求我判断适合走 OpenSpec 规划，正在帮你发起。"
```

然后直接读状态 + 分发到对应的 opsx 命令。

### 直接处理，不提 ops

用户请求足够简单、你判断不需要规划就能做好，或用户已明确说"直接写 / 不用流程 / 跳过"：

- 纯提问、代码解释、代码审查
- 一行小改（"改名"/"改个常量"）
- 纯排错

直接处理，不主动走 spec 流程。

### 灰色地带才追问

用户描述不够具体、你判断不了该不该走流程时，才问一句——用具体的功能性问题而非"要不要走 /ops"来追问：

```
"你说登录模块太乱——是想重构它，还是排查某个具体的 bug？"
```

用户的回答自然会把方向定下来，不需要提及 ops 这个概念。

## 裸调 `/ops`(无参数)——状态面板

当用户敲 `/ops` 不带任何描述时,读状态并以可读方式展示,而非当成"功能描述"错误分发给 propose:

1. 运行 `openspec list --json` 和 `openspec status --change <id> --json`。
2. 展示摘要:
   - 无活跃 change:『当前项目没有进行中的改动。要发起新改动的话,描述一下你想做什么就行。』
   - 有活跃 change:列出每个 change 的进度(artifact 完成情况 / tasks 进度),问『你想继续哪个,还是开新的?』

这是用户的"仪表盘"——敲 `/ops` 看现状,再决定下一步。

## 决策流程

### 第一步:读真实状态

```bash
openspec list --json                    # 有没有活跃 change?各自什么状态?
openspec status --change <id> --json    # 某个活跃 change 卡在哪个 artifact?
```

### 第二步:判意图并分发

| 状态 + 用户想表达的 | 分发到 |
|---|---|
| 想做新功能 / 改动;或无活跃 change 且在描述需求 | `/opsx:propose <描述>` |
| 想讨论、研究、不确定、"能不能/怎么办";信息还不足以动手 | `/opsx:explore <话题>` |
| 有活跃 change,规划就绪,要写代码 / "实现" / "开始做" | `/opsx:apply [change]` |
| 功能做完了,"归档 / 完成 / done" | `/opsx:archive [change]` |
| 说"继续 / 下一步",且规划(artifact)还没齐 | `/opsx:propose`(它会补齐到 apply-ready) |
| 说"继续 / 下一步",且 artifact 已齐、tasks 没做完 | `/opsx:apply` |

**消歧原则:**
- 状态先砍分支:没有活跃 change + 描述功能 → propose;有活跃 change + "做吧" → 看 status 决定 propose 还是 apply。
- 只有状态无法决定时才追问一句(例:有活跃 change,用户又冒出一个**全新**功能——插进去还是新开?)。

### 第三步:交接

播报选择后,**交接给对应的 opsx 工作流**(执行 `/opsx:<命令>`,或其配套 `openspec-<命令>` skill),由它接管。你的职责到此结束——停顿、确认、artifact 生成等细节都由该命令自己处理,不要替它做。

## explore 何时触发

不靠关键词。**默认偏向行动**——propose 自己也会在上下文不清时追问,所以能进 propose 就别拦着去 explore。只有以下**信息不足以启动 propose** 时才转 explore:

1. 描述太泛,连"要解决什么问题 / 成功标准"都填不出;
2. 一句话里塞了多个可独立的功能,该先理清拆几个 change;
3. 用户明显在"想 / 比较 / 纠结",而非要推进某个已知改动。

## 边界

- **不做官方已做的**:checkpoint 停顿、review 强度、artifact 生成——全由 opsx 命令负责,ops 不重复。
- **不锁执行体系**:ops 只到"分发"为止。
- 若检测到 `.specify/`(Spec-Kit),提醒用户这是竞争关系,不要混用。
