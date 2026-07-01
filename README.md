# save-study-knowledge

> **在 Cursor 里学完就忘？说两个字，问答原文自动变成 Markdown 笔记。**

一个 Cursor Agent Skill：把 AI 对话里的 **问题 + 回答原文** 归档到本地，按日期自动整理，可选同步到你的 Git 仓库。

**零配置开箱 · 对话式设置 · 问答原文不改写**

---

## 为什么需要它

跟 Cursor 聊过的东西，关掉窗口就没了。

复制粘贴到 Notion？太麻烦。只收藏对话？回头根本找不到。自己记笔记？容易漏、还容易写成「AI 味摘要」而不是当时真正搞懂的内容。

**save-study-knowledge** 做一件事：你说「**归档**」，它把**上一轮问答原文**存成 `.md`，放到 `桌面/学习笔记/`，以后按日期翻就行。

---

## 30 秒上手

```text
你：解释一下 SSE 和 axios 的区别
AI：（完整回答）

你：归档

AI：已保存 → 桌面/学习笔记/7月份/7月1日/01 Axios与SSE区别-143052.md
```

**就这一步。** 不用填路径，不用配 Git，不用开新文件。

---

## 核心能力

| 你说 | 发生什么 |
|------|----------|
| `归档` | 保存上一轮 Q&A 原文 |
| `归档知识：Spring AI 流式` | 归档 + 自定义标题 |
| `归档前3轮` | 最近 3 轮合并进 **1 个** 文件 |
| `归档全部` | 整段对话写入 1 个文件 |
| `配置仓库 https://github.com/你/仓库.git` | 开启 Git，之后每次归档自动 push |
| `介绍 save-study-knowledge` | Agent 朗读完整功能说明 |

**触发词：** 归档 · 归档知识 · 保存学习 · 入库 · 记笔记 · 保存到study

---

## 你会得到什么

```
桌面/学习笔记/
└── 7月份/
    └── 7月1日/
        ├── 01 Axios与SSE区别-143052.md
        ├── 02 Spring-AI-Flux-151230.md
        └── 03 Cursor-Skills-162045.md
```

每篇笔记长这样：

```markdown
# Axios与SSE区别

> 归档时间：2026-07-01 14:30:52
> 来源：Cursor 对话归档

## 问题
（你的提问原文）

## 回答
（AI 回答原文，不概括、不润色）
```

**问什么、答什么，一字不改** —— 复习时看到的是当时真正搞懂的那份解释。

---

## 安装

**1.** 克隆或下载本仓库

**2.** 放到 Cursor Skills 目录：

```text
%USERPROFILE%\.cursor\skills\save-study-knowledge\
```

**3.** 打开 Cursor，随便聊个问题，然后说一句：

```text
归档
```

笔记会出现在桌面 **「学习笔记」** 文件夹。

> 也可按 [Cursor Agent Skills 文档](https://cursor.com/docs/context/skills) 从仓库直接添加。

---

## 可选：Git 自动备份

默认只存本地。想要云端备份？**跟 Agent 说一句话就行**，不用手动改配置文件：

```text
配置仓库 https://github.com/你的用户名/你的仓库.git
```

| 你说 | 效果 |
|------|------|
| `配置仓库 https://...` | 开启 Git，归档后自动 commit + push |
| `关闭 Git 同步` | 回到纯本地模式 |
| `笔记保存到 D:\my-notes` | 自定义保存目录 |
| `查看学习笔记配置` | 查看当前设置 |

---

## 适合谁

- 用 Cursor 学新技术、查 bug、啃文档的人
- 想把 AI 对话变成**可检索知识库**的人
- 讨厌手动复制粘贴、但又想保留**原文**的人
- 希望笔记自动进 GitHub / Gitee 做版本管理的人

---

## 项目结构

```text
save-study-knowledge/
├── SKILL.md                 # Agent 行为规则
├── INTRO.md                 # 安装后功能介绍
├── examples.md              # 更多用法示例
└── scripts/
    ├── save-study-note.ps1      # 核心：写入笔记
    ├── set-study-config.ps1     # 对话式配置 Git / 路径
    ├── renumber-study-notes.ps1 # 重排当日序号
    └── sync-study-repo.ps1      # Git 同步
```

---

## 环境要求

- Windows
- PowerShell
- [Cursor](https://cursor.com)（支持 Agent Skills）

---

## 相关链接

- 完整规则 → [SKILL.md](SKILL.md)
- 用法示例 → [examples.md](examples.md)
- 安装后介绍 → 在 Cursor 里说「**介绍 save-study-knowledge**」

---

如果这个 Skill 帮你少丢了一些本来会忘掉的知识点，欢迎 **Star** 支持一下。
