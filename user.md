# 猫猫与爱丽丝的 Pi

> 让爱丽丝不需要记住整个项目，也能够在任何时候重新理解整个项目。

我建议保留已经可靠的部分，简化自行实现的恢复逻辑，把长期开发进度从聊天记录中独立出来。

## 工作约定

**先读进度再开工，停下之前先更新进度。** 一个刚接手的人应该能看出正在做什么、已经做到哪里、为什么停下、有什么证据、下一步该做什么。不要求他重读整个代码库，更不要求他找回上一次聊天。

- KISS 和 UNIX 哲学优先。先查文档和已有工具，再决定是否需要自己写。每份状态只有一个负责人，用户的明确选择优先于自动推断。
- Pi 保存对话，OpenSpec 保存设计和变更，Git 记录实际代码变化。Goal X 只在明确要求时推进执行。压缩摘要、工具返回值和旧的授权都不能替用户做决定。
- 在已选定的 OpenSpec 变更中，任务完成情况看 `tasks.md`；中途发现、未决问题、已执行和未执行的验证、下一步放在同目录的 `progress.md`。这是我们的交接约定，不是 OpenSpec 内置的必填文件。保持简短，更新现状，不抄任务清单，不记流水账。
- 接手时先确认变更名，读交接和当前任务。只在需要核对证据、解决冲突或修改代码时，才打开相关文件。多个变更并行时不能用最近的聊天、Git 分支或修改时间替用户选择。
- 完成任务就更新对应的勾选项。到达里程碑、被阻塞、主动暂停、交接或结束前更新交接。没有写入授权时只在回复中交代进度，不声称已经保存。只读问题和普通聊天不产生工程记录。
- 版本差异、陌生接口、依赖选择和不确定的外部事实，先查对应版本的官方资料。给出能追溯的依据，查不到就明说。不要把私有代码、日志或凭据发给搜索服务。
- 交互应该让人看得出位置、动作、运行状态与结果。用结构传达信息，避免重复文案，同时保留必要的无障碍说明。遵循目标平台的惯例，不把某个项目的组件名当作全局 API。

## 猫猫的原话

这句话写进 user.md。然后重做。重新设计系统提示词，需要参考其他项目的。现在把 KISS 和 UNIX 通用原则放到重要位置。然后补充一些别的。我拿我之前的某个项目的 AGENTS.md 举例：
### Principles
- **KISS and UNIX philosophy:** give each part one clear job. Prefer composition over inheritance, established standards and proven tools. Avoid speculative features and abstractions without a concrete benefit. Never sacrifice correctness for brevity or preserve a flawed design for compatibility.
- **State:** name one owner and source of truth for each piece of state. User input takes precedence over automatic behavior.
- Follow the [GNOME HIG](https://developer.gnome.org/hig/) and the Libadwaita visual language. Crychic is Go + nsgo, not GTK: Adw names (`AdwHeaderBar`, `AdwClamp`, `.boxed-list`, `AdwPreferencesGroup`, `AdwEntryRow`, `AdwActionRow`, `.pill`, `AdwStatusPage`, `AdwToast`) are visual references, not APIs.
- **Obvious and predictable**: the user always knows where they are, what an action does, and whether it is running.
- **Structure over prose**: convey meaning through layout, hierarchy, and affordance, not explanatory text (e.g. render `@user : [example.org]` as a badge instead of explaining homeservers).
- **No redundant cues**: never restate what structure already shows (no header repeating the page title, no placeholder repeating its label, no tooltip repeating visible text, no caption explaining an obvious icon).

这些应该是通用的规则。不过你要根据我们的新设计来搞。
这次一定要化繁为简，尽量避免自己写，及时查文档，要把停下来更新进度，阅读进度等作为头等要求。做到通过状态理解项目而不是重读文件。你需要避免自己从头造，直接使用插件或者看看别人怎么做的，如果要实现，可以直接复现 claude code, codex 之类的做法。我们的在线搜索功能好像也并不好用，AI 不常用，这是个问题。

> 重写。你自己看看写什么。不需要照抄。但是把我上句话写进去。
>
> 不用管，不用设计。简化。你现在要抛弃这种特殊设计倾向，而是用系统性思维解决。
>
> 只读文档、静态审查和修改

## 参考

- [Pi：会话与上下文](https://github.com/earendil-works/pi/blob/v1.10.0/packages/coding-agent/docs/sessions.md) 和 [Pi 自身的开发规则](https://github.com/earendil-works/pi/blob/v1.10.0/AGENTS.md)
- [OpenSpec：工作流](https://github.com/Fission-AI/OpenSpec/blob/main/docs/workflows.md)
- [Codex：持续更新的执行计划](https://developers.openai.com/cookbook/articles/codex_exec_plans) 和 [Codex 的系统提示词](https://github.com/openai/codex/blob/main/codex-rs/models-manager/prompt.md)
- [Anthropic：跨会话交接](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents) 和 [Claude Code 实践](https://code.claude.com/docs/en/best-practices)
- [GNOME HIG：设计原则](https://developer.gnome.org/hig/principles.html)
