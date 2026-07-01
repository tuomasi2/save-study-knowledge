---
name: save-study-knowledge
description: >-
  MUST read and follow $env:USERPROFILE/.cursor/skills/save-study-knowledge/SKILL.md.
  Cursor Agent Skill: archive Q&A from dialog as Markdown to Desktop/学习笔记.
  User says 归档 to save the last Q&A verbatim. Zero config by default; Git via 配置仓库 URL.
  ALWAYS apply when user says 归档, 归档知识, 保存学习, 入库, 记笔记, 保存到study, save-study-knowledge,
  or asks to archive/save the knowledge just explained. Execute file write in the same turn.
  DEFAULT scope: ONLY the single Q&A round immediately BEFORE the archive trigger message.
  Do NOT archive the whole conversation unless user explicitly asks (e.g. 归档全部).
  ONE archive trigger = ONE markdown file (even when user asks for 前N轮 or 归档全部 — all rounds in that file).
  Content MUST match the dialog verbatim (user question + assistant answer) — do NOT rewrite.
  Document H1 title and -Title/filename stem MUST use the same short topic name (not user question).
  Git push is opt-in via 配置仓库 conversation or scripts/config.ps1 (disabled by default).
  When user asks for intro/help (介绍, 怎么用, 帮助, 刚装好), read INTRO.md and present it — do NOT archive.
---

# 学习笔记归档（save-study-knowledge）

## 功能介绍（不触发归档）

用户消息包含以下**任一**表述时，**读取 [INTRO.md](INTRO.md) 并向用户展示功能介绍**（可略作口语化，但须保留：默认路径、触发词、无需 Git、可选配置项）。**禁止**在本轮执行归档：

- `介绍 save-study-knowledge` / `介绍学习笔记` / `save-study-knowledge 介绍`
- `save-study-knowledge 怎么用` / `这个 skill 怎么用` / `学习笔记 skill 帮助`
- `刚装好` / `安装好了` / `save-study-knowledge 帮助`

介绍末尾可提示：「装好后直接说 **归档** 即可使用；要说 **配置仓库 https://...** 可开启 Git 同步。」

---

## 对话配置（不触发归档）

用户通过对话修改配置时，**调用 `set-study-config.ps1`** 写入 `scripts/config.ps1`，**禁止**让用户手动编辑文件。

### 配置 Git 仓库

用户消息包含仓库 URL，且意图为配置/绑定/同步仓库时（示例）：

- `配置仓库 https://github.com/user/repo.git`
- `笔记同步到 https://gitee.com/user/repo.git`
- `推送到 github.com/user/repo`

**执行：**

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.cursor\skills\save-study-knowledge\scripts\set-study-config.ps1" -RemoteUrl "{完整 HTTPS URL}"
```

- 用户提供 `github.com/user/repo` 等形式时，补全为 `https://github.com/user/repo.git`
- 配置成功后回复：已启用 Git 同步 + 仓库地址 + 保存路径（默认桌面/学习笔记）
- **不要**在本轮执行归档

### 关闭 Git

用户说 `关闭 Git 同步` / `取消 git` / `不要推送了` 等：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.cursor\skills\save-study-knowledge\scripts\set-study-config.ps1" -DisableGit
```

### 修改保存路径

用户说 `笔记保存到 D:\notes` / `改路径到 xxx`：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.cursor\skills\save-study-knowledge\scripts\set-study-config.ps1" -BasePath "{路径}"
```

### 查看当前配置

用户说 `查看学习笔记配置` / `当前 git 配置`：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.cursor\skills\save-study-knowledge\scripts\set-study-config.ps1" -Show
```

---

## 触发条件

用户消息包含以下**任一**关键词时，**在本轮回复末尾执行归档**（即使用户只发了关键词）：

- `归档`
- `归档知识`
- `保存学习`
- `入库`
- `记笔记`
- `保存到study`
- `save-study-knowledge`

若用户指定了主题（如「归档知识：Spring AI 流式」），该主题作为**唯一标题**；**正文仍以对话原文为准**。

---

## 归档范围（最重要）

### 默认：只归档「上一轮」

用户**仅**说「归档」等触发词、**未**指定范围时：

- **只归档 1 轮**：触发「归档」的这条用户消息**之前**，最近的一对 **用户提问 + assistant 对该提问的完整回答**
- **禁止**扫描整段对话、禁止把历史所有 Q&A 批量归档
- **禁止**把「归档」这条指令本身当作要归档的问题（除非用户在同一条里写了明确要问的内容并指定归档该内容）

**一轮的定义：**

```
用户消息 A  →  assistant 回复 B   =  1 轮
```

若 assistant 连续多条工具/思考后只对应用户 A 的一次提问，仍算 **1 轮**，回答取 assistant 面向用户的**最终完整回复**（非工具日志）。

### 用户指定多轮（同一文件）

用户消息中若出现以下表述，按 **N 轮** 从近到远归档，**全部写入同一个 md 文件**（一次触发只生成 **1** 个文件）：

| 用户说法示例 | 归档范围 |
|---|---|
| `归档前2轮` / `归档最近两轮` / `归档上两轮` | 触发消息之前的 **2** 轮 Q&A |
| `归档前3轮` / `归档最近3轮` | **3** 轮 |
| `归档前N轮` | **N** 轮（N 为阿拉伯数字） |

- 计数起点：紧挨「归档」指令之前的第 1 轮为「第 1 轮」，向前递增
- **禁止**为每一轮分别调用脚本、禁止生成多个文件
- 文档 **H1 / 文件名** 用**一个**短主题名（用户指定主题优先；否则根据多轮共同主题归纳，2–30 字）

### 用户要求全量（必须明确说）

**仅当**用户明确出现以下表述时，才允许归档整段对话多轮（仍 **只生成 1 个文件**，每轮一节）：

- `归档全部`
- `归档整个对话`
- `归档本会话`
- `全部归档`

未出现上述表述时，**一律不得**默认全量归档。

### 用户指定单轮主题

- `归档：Spring AI 流式` → 仍只归档默认的 **上一轮**，但标题用 `Spring AI 流式`
- `把上面关于 Apifox 的归档` → 归档**最近一轮**且内容与 Apifox 相关的那一轮；若当前上一轮不是 Apifox，向用户确认或取最近匹配的一轮

---

## 核心原则

### 1. 一问一答，对话原文

- 每篇 = **用户问题原文**（写在 `## 问题`）+ **assistant 回答原文**（写在 `## 回答`）
- 禁止概括、润色、合并改写
- 禁止只存回答、省略问题

### 2. 大标题与文件名一致（短主题名）

**文档 `#` 一级标题、脚本 `-Title` 参数、文件名主体，三者使用同一字符串。**

标题用**简短主题名**，**不要**直接把用户问句当作 H1/文件名。

| 用户问题 | 唯一标题（H1 = -Title = 文件名主体） |
|---|---|
| `为什么axios，sse有什么区别` | `Axios与SSE区别` |
| `@AiChatMessageController.java 为什么这个stream流接口是这样的` | `AI聊天流式接口设计` |

**标题取值规则（按优先级）：**

1. 用户指定的归档主题（如「归档：Spring AI 流式」→ `Spring AI 流式`）
2. **短主题名**：根据**该轮**知识点归纳，2–30 字
3. assistant 回答的第一个 `##` 标题（若已是合适短题）
4. **最后才考虑**用户问句（须去掉 `@文件` 并缩短）

文件名：`{序号} {短主题名}-{HHmmss}.md`

- **序号**：当日目录内从 `01` 起递增，**序号与主题名之间空一格**
- 脚本自动取当日已有最大序号 + 1；`-Title` / H1 **不含序号**
- 示例：`03 Axios与SSE区别-122522.md`

## Markdown 文档模板

### 单轮（默认）

```markdown
# {短主题名 — 与 -Title 完全相同}

> 归档时间：{YYYY-MM-DD HH:mm:ss}
> 触发词：{用户使用的关键词}
> 归档范围：上一轮
> 来源：Cursor 对话归档

---

## 问题

{该轮用户提问原文}

## 回答

{该轮 assistant 回答原文}
```

### 多轮（前 N 轮 / 归档全部）

同一文件内按时间从近到远排列；**第 1 轮** = 紧挨归档指令前最近一轮。

```markdown
# {短主题名 — 与 -Title 完全相同}

> 归档时间：{YYYY-MM-DD HH:mm:ss}
> 触发词：{用户使用的关键词}
> 归档范围：前{N}轮（共 {N} 轮）
> 来源：Cursor 对话归档

---

## 第 1 轮

### 问题

{第 1 轮用户提问原文}

### 回答

{第 1 轮 assistant 回答原文}

---

## 第 2 轮

### 问题

{第 2 轮用户提问原文}

### 回答

{第 2 轮 assistant 回答原文}

---

（依此类推至第 N 轮）
```

## 目录与文件规则

默认根目录：`桌面/学习笔记/{M}月份/{M}月{D}日/{序号} {短主题名}-{HHmmss}.md`

- 可通过 `scripts/config.ps1` 自定义保存路径（见下方「配置」）
- **每次归档触发 = 新建 1 个文件**，不覆盖
- **无论归档 1 轮还是前 N 轮 / 全部，都只调用脚本 1 次**

## 执行步骤

1. **确定范围**：默认 1 轮；解析用户是否指定 `前N轮` / `全部`。
2. **定位 Q&A**：只取范围内的各轮 user + assistant 原文，**不读无关历史**。
3. 确定**一个**短主题名 `TITLE`（多轮时覆盖整篇，不要每轮各起一个文件名）。
4. 按单轮或多轮模板拼成**一份** Body → **只调用一次** `save-study-note.ps1 -Title "{TITLE}"`（自动落盘；若已启用 Git 则同步推送）。
5. 自检：范围、轮数、H1、各轮原文、仅一个输出路径。
6. 回复：**已保存** + 本地路径（一条）+（若启用 Git）推送结果 + 本轮归档包含几轮 Q&A。

---

## 配置

**推荐：直接跟 Agent 说，无需手动改文件。**

| 你说 | 效果 |
|------|------|
| `配置仓库 https://github.com/user/repo.git` | 开启 Git，归档后自动 push |
| `关闭 Git 同步` | 只存本地，不再推送 |
| `笔记保存到 D:\my-notes` | 改本地保存目录 |
| `查看学习笔记配置` | 显示当前路径与 Git 状态 |

Agent 会调用 `scripts/set-study-config.ps1` 自动生成 `config.ps1`（本地私有，不提交 Git）。

**默认行为**：笔记仅保存到桌面 `学习笔记`，不自动提交任何远程仓库。

## Git 同步（可选）

仅在用户通过对话配置仓库，或 `config.ps1` 中 `$StudyNotesGitEnabled = $true` 且填写 `$StudyNotesRemoteUrl` 后生效。

- **仓库目录**：与 `$StudyNotesBasePath` 相同（笔记 + skills 镜像同一目录）
- **Skills 镜像**：`{BasePath}/skills/save-study-knowledge/`
  - **编辑源（权威）**：`$env:USERPROFILE\.cursor\skills\save-study-knowledge\`
  - 每次 push 前，`sync-skills-to-repo.ps1` 会把 Cursor 侧 Skill **整目录复制**到 `skills/` 下
- **时机**：
  - 归档：`save-study-note.ps1` →（若启用 Git）同步 skills → commit → push
  - 重排序号：`renumber-study-notes.ps1` →（若启用 Git）同步 skills → push
  - **仅改 Skill 未归档**：改完 Skill 后，可手动执行 `sync-study-repo.ps1 -All`
- **提交信息**：
  - 归档：`docs(study): 归档 {短主题名}`
  - 重排：`docs(study): 重排学习笔记序号`
  - 仅 Skill：`chore(skills): 更新 save-study-knowledge`
- 若 push 失败，仍须告知本地已保存及失败原因

## 注意事项

- 笔记默认写入桌面 `学习笔记` 文件夹
- 未触发关键词时不自动归档
- **默认禁止全对话归档**；违反范围视为未遵守 Skill

## 脚本

**新建归档：**

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.cursor\skills\save-study-knowledge\scripts\save-study-note.ps1" -Title "Axios与SSE区别" -BodyFile "..."
```

**重排当日序号：**

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.cursor\skills\save-study-knowledge\scripts\renumber-study-notes.ps1"
```

**手动同步 Git（笔记 + skills，需先配置仓库）：**

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.cursor\skills\save-study-knowledge\scripts\sync-study-repo.ps1" -CommitMessage "docs(study): 手动同步" -All
```

**对话配置 Git / 路径：**

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.cursor\skills\save-study-knowledge\scripts\set-study-config.ps1" -RemoteUrl "https://github.com/user/repo.git"
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.cursor\skills\save-study-knowledge\scripts\set-study-config.ps1" -DisableGit
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.cursor\skills\save-study-knowledge\scripts\set-study-config.ps1" -Show
```

**仅同步 Skills 到仓库并 push：**

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.cursor\skills\save-study-knowledge\scripts\sync-study-repo.ps1" -CommitMessage "chore(skills): 更新 save-study-knowledge" -All
```

`-Title` 必须与 Body 中 `#` 一级标题**字符级一致**（不含序号）。
