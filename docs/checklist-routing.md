# 清单路由说明

当前仓库包含 4 个总清单、27 个领域子清单和 3 个按需读取的用户工作流。数量由 `scripts/validation-rules.conf` 统一校验；工作流的具体路由以主 skill 为唯一来源。

## 路径解析

`CHECKLIST_ROOT` 是清单根目录的逻辑标识，不是需要设置的环境变量。

Codex 的解析顺序为：

~~~text
当前项目/.codex/checklists/
    ↓ 不存在对应总清单时
当前项目/.claude/checklists/
    ↓ 不存在对应总清单时
~/.codex/checklists/fullstack-quality-kit/
    ↓ 不存在对应总清单时
~/.claude/checklists/fullstack-quality-kit/
    ↓ 所有位置都不存在时
报告清单缺失
~~~

Claude Code 的解析顺序为：

~~~text
当前项目/.claude/checklists/
    ↓ 不存在对应总清单时
当前项目/.codex/checklists/
    ↓ 不存在对应总清单时
~/.claude/checklists/fullstack-quality-kit/
    ↓ 不存在对应总清单时
~/.codex/checklists/fullstack-quality-kit/
    ↓ 所有位置都不存在时
报告清单缺失
~~~

第一个包含对应总清单文件的目录生效；同一审查过程不混用多个位置的版本。路径解析以[主 skill「清单联动」](../skills/fullstack-review/SKILL.md#清单联动)为准，管理区块、子 skill 和总清单均引用该节。不得回退到其他项目目录，也不得读取没有被当前任务触发的领域清单。

## 触发链路

~~~text
任务变更
    ↓
宿主全局规则（AGENTS.md 或 CLAUDE.md）的授权和触发规则
    ↓
fullstack-review
    ↓ 获准写入时先按领域加载开发规范
实施变更
    ↓ 按实际影响范围审查
专业子 skill、总清单与领域子清单
~~~

## 工作流路由

fullstack-review 是工作流和专业子 skill 的唯一主入口。3 个用户工作流分别处理需求澄清、图形化说明和用户流程验收；设计确认与修改后验证由 AGENTS.md 的维护工程规则约束，不再对应独立工作流文件。

工作流文件、触发条件和完成后的处理以 [fullstack-review 主 skill](../skills/fullstack-review/SKILL.md) 中的路由表为准；本文不重复维护同一张表。

~~~text
fullstack-review
    ↓ 命中条件时按需读取
工作流
    ↓ 完成后返回
fullstack-review
    ↓ 按技术范围路由
专业子 skill
~~~

- 授权规则、总清单和领域子清单的门禁优先于工作流；工作流不得绕过或替代它们。
- 只有满足触发条件时才读取对应工作流，普通代码审查不得无条件加载全部工作流。
- 工作流不改变 Java、Spring Boot、数据库、数据访问、前端、安全和测试等专业子 skill 的职责与路由。
- 命中条件的工作流文件缺失时，必须报告缺失，并回退到 fullstack-review 的默认流程。

## 总清单映射

| 触发条件 | 总清单 | 领域子清单目录 |
|---|---|---|
| 代码、配置或脚本写入 | CODE_REVIEW_CHECKLIST.md | code-review/ |
| 业务行为、接口结果或页面交互变化 | BUSINESS_TEST_CHECKLIST.md | business-test/ |
| 数据库写入或结构变更 | DB_CHANGE_CHECKLIST.md | db-change/ |
| 用户明确要求整理外部接口文档 | EXTERNAL_API_DOC_CHECKLIST.md | external-api-doc/ |

## 使用约束

- 总清单负责共同门禁，领域子清单负责专项检查。
- 子 skill 不替代总清单，也不绕过用户授权、备份和验证。
- 只读取当前任务实际涉及的总清单和领域子清单。
- 所有候选路径都找不到清单时，必须报告缺失，不得假设检查已完成。
