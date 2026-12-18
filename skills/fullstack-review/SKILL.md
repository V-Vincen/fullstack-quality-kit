---
name: fullstack-review
description: Apply development rules before writing code, configuration or scripts. Review full-stack applications and generate test cases for Java, Spring Boot, databases, data access, frontend and security. Use for implementation, fixes, reviews and test generation.
---

# Fullstack Review

在编写代码前按技术栈加载开发规范，审查时依据实际证据判断问题，涉及测试时生成常规测试用例。按受影响范围读取子 skill，避免加载无关规则。

## 工作模式

fullstack-review 始终是唯一主入口。开始任务时，先遵循宿主全局规则（AGENTS.md 或 CLAUDE.md）中的授权、范围、备份、验证和交付规则，再根据用户任务决定是否读取工作流；工作流只补充执行步骤，不替代现有总清单、领域子清单或专业子 skill。

按以下路由表读取当前任务相关的工作流，不得默认加载全部工作流：

| 触发条件 | 工作流文件 | 完成后的处理 |
|---|---|---|
| 需求、范围或验收标准不清 | `workflows/preflight-grill.md` | 返回主流程继续路由，未回答内容标记为待确认。 |
| 用户要求画图或关系复杂 | `workflows/visualization.md` | 基于真实文件和已验证路由输出 Mermaid。 |
| 用户要求用户流程或上线前体验验收，或审查覆盖核心用户流程 | `workflows/user-journey-acceptance.md` | 从真实用户入口验收后，返回主流程继续路由。 |

工作流之间可以按实际任务组合。优先澄清不明确的需求；涉及新增或结构调整时先形成可确认的设计；写入后执行验证；图形化说明可在已有真实文件和路由证据的基础上补充。

- 工作流不能扩大用户授权范围，也不能把设计方案、问题澄清或验证计划视为修改授权。
- 工作流完成后必须回到本主流程，继续选择专业子 skill 和触发实际相关的总清单、领域子清单。
- 命中触发条件但工作流文件缺失时，必须报告缺失文件，并使用本主 skill 的已有默认流程继续处理。
- 普通且范围明确的代码审查不读取无关工作流；例如明确的 Java 审查仍只按实际范围读取 `backend/java-review/SKILL.md` 和必要清单。

## 开发规范

获准编写或修改代码、配置、脚本时，首次写入前读取 `rules/development/common.md`，再按实际文件和行为组合下表各项。新增领域时补读。纯讨论和无关文档任务跳过。只读审查按需引用对应规范核对项目约定，保持只读。

安装后表中路径相对于当前主技能目录。维护源码时相对于工具包仓库根目录。同一次任务使用同一来源，缺失时报告具体路径和未覆盖项，按宿主与项目已有规则完成可验证部分。

| 触发条件 | 规范 |
|---|---|
| Java 源码及 Java 项目自定义 YAML | `rules/development/java.md` |
| Java Web 控制器、Spring Boot 配置、Bean、事务或消息 | `rules/development/springboot.md` |
| HTML、CSS、JS、TS、Vue、React 及组件状态 | `rules/development/frontend.md` |
| Mapper、Repository、ORM、JDBC 或查询构造 | `rules/development/data-access.md` |
| SQL、表结构、索引、并发写入或迁移 | `rules/development/database.md` |
| 身份、权限、外部输入、敏感信息、外部调用或安全配置 | `rules/development/security.md` |

例如修改带租户校验的 Java Spring Boot 控制器时，读取通用、Java、Spring Boot 和安全规范。涉及 Mapper 或 SQL 时再补读数据访问或数据库规范。

创建、修改或审查项目自有文件时，按需使用宿主已安装的专项技能。JS、JSX、MJS、CJS、TS、TSX 和 Vue 注释使用 `code-comments`，TypeScript 公开接口或文档生成加用 `typescript-docs`，Vue 单文件组件和组合式函数加用 `vue`，Java 和对应 YAML 使用 `java-docs`。缺少专项技能时使用内置规范并说明缺项。遵循更具体的项目约定，避免因技能示例扩大修改范围。

完成写入后按「清单联动」验收，交付时列出实际读取的规范及验证结果。

## 路由规则

根据实际文件、入口、依赖和用户请求选择子 skill：

- Java 代码、领域逻辑、并发、JVM、异常、资源管理：读取 `backend/java-review/SKILL.md`。
- Spring Boot 配置、Web 接口、事务、缓存、消息、生命周期：读取 `backend/springboot-review/SKILL.md`。
- 数据库表结构、SQL、索引、事务、锁、迁移、回滚，以及 MySQL、PostgreSQL、Oracle、SQL Server、SQLite 等数据库引擎：读取 `backend/database-review/SKILL.md`。
- MyBatis、JPA/Hibernate、JDBC、Mapper、Repository、ORM 查询和数据访问实现：读取 `backend/data-access-review/SKILL.md`。
- HTML、CSS、JavaScript/TypeScript、React/Vue、页面交互、构建和浏览器兼容：读取 `frontend-review/SKILL.md`。
- 认证授权、输入处理、注入、Token、敏感信息、依赖和接口安全：读取 `appsec-review/SKILL.md`。
- 用户要求测试、验收、回归或测试代码：读取 `test-generation/SKILL.md`。

一次任务可以组合多个子 skill。例如登录功能通常同时读取 `frontend-review`、`springboot-review`、`appsec-review` 和 `test-generation`。

## 清单联动

清单路径解析：`CHECKLIST_ROOT` 按当前宿主的顺序逐个目录解析，第一个包含对应总清单文件的位置生效；同一审查过程中所有领域子清单都从该位置读取，不混用多个位置的版本。

在 Codex 中：

~~~text
1. 当前项目/.codex/checklists/
2. 当前项目/.claude/checklists/
3. ~/.codex/checklists/fullstack-quality-kit/
4. ~/.claude/checklists/fullstack-quality-kit/
5. 都不存在：报告清单缺失，不得回退到其他项目目录
~~~

在 Claude Code 中：

~~~text
1. 当前项目/.claude/checklists/
2. 当前项目/.codex/checklists/
3. ~/.claude/checklists/fullstack-quality-kit/
4. ~/.codex/checklists/fullstack-quality-kit/
5. 都不存在：报告清单缺失，不得回退到其他项目目录
~~~

本节中的 `code-review/`、`business-test/`、`db-change/` 和 `external-api-doc/` 路径均相对于 `CHECKLIST_ROOT`；`CHECKLIST_ROOT` 仅是逻辑标识，不要求设置环境变量。子 skill 和总清单不重复维护这段说明，统一按本节解析。

始终遵循宿主全局规则（`AGENTS.md` 或 `CLAUDE.md`）中的授权、范围、备份、验证和交付规则。根据实际变更触发总清单，再读取总清单列出的领域子清单：

- 代码、配置或脚本写入：读取 `CHECKLIST_ROOT/CODE_REVIEW_CHECKLIST.md`，并按技术范围读取 `code-review/` 下的子清单。
- 业务行为、接口结果或页面交互变化：读取 `CHECKLIST_ROOT/BUSINESS_TEST_CHECKLIST.md`，并按测试范围读取 `business-test/` 下的子清单。
- 数据库写入或结构变更：读取 `CHECKLIST_ROOT/DB_CHANGE_CHECKLIST.md`，并按变更类型读取 `db-change/` 下的子清单。
- 用户明确要求扫描、整理或生成外部接口文档：读取 `CHECKLIST_ROOT/EXTERNAL_API_DOC_CHECKLIST.md`，并按整理阶段读取 `external-api-doc/` 下的子清单。

子 skill 只负责领域分析、问题识别、修改建议和测试生成，不得跳过用户确认、总清单或领域子清单。交付时报告使用的子 skill、总清单、领域子清单、验证结果和未覆盖项。

### 子 skill 与领域子清单映射

| 子 skill | 主要领域子清单 |
|---|---|
| `java-review` | `code-review/java-quality.md` |
| `springboot-review` | `code-review/springboot-quality.md`、`business-test/api-behavior.md` |
| `database-review` | `code-review/database-quality.md`、`db-change/schema-definition.md`、`db-change/sql-index-performance.md` |
| `data-access-review` | `code-review/data-access-quality.md`、`code-review/security-code-quality.md`、`business-test/regression-suite.md` |
| `frontend-review` | `code-review/frontend-quality.md`、`business-test/frontend-interaction.md` |
| `test-generation` | `business-test/business-test-baseline.md`、`business-test/api-behavior.md`、`business-test/regression-suite.md` |
| `appsec-review` | `code-review/security-code-quality.md`、`business-test/permission-boundary.md`、`external-api-doc/api-security.md` |

## 工作方式

1. 先检查项目说明、构建文件、依赖、目录结构、入口和已有测试，确认实际技术栈；不要根据目录名称臆测实现。
2. 明确本次审查范围、未覆盖范围和验收目标。只审查用户授权的代码和配置，不擅自修改业务实现。
3. 读取与变更相关的子 skill，结合跨层调用链检查输入、处理、持久化、响应和页面展示是否一致。
4. 以代码、配置、日志、测试结果或接口数据为证据。无法验证的内容标记为“待确认”，不直接称为缺陷。
5. 先报告阻断性和高风险问题，再报告一般问题和可选优化；同一根因造成的多个表现合并说明。
6. 完成后复核受影响的入口、接口、页面、数据访问和测试范围，记录未验证项目。

## 需求、增量与质量门禁

对新增功能、跨文件修改或需求不完整的任务，先形成最小验收摘要，不强制创建额外规格文件：

- 目标与用户或业务价值、当前假设和待确认事项。
- 本期范围、非本期范围、受影响入口和关键边界。
- 项目实际可用的构建、静态检查、测试和运行命令。
- 可观察、可复现的验收标准，以及失败、回滚和数据影响限制。

实施或修复按可独立验收的小步推进。每步只改变一个逻辑目标，保持项目处于可构建、可测试状态；先运行受影响的定向检查，再按影响范围扩展回归。提交、分支和推送仍按宿主授权执行，小步验证不等同于必须提交。

涉及构建、测试、发布或部署时，从项目文档、构建配置和 CI 识别实际门禁，只执行存在且与范围相关的命令。按项目依赖关系排列静态检查或类型检查、单元测试、集成/API/数据库测试、端到端或用户流程验收、构建或打包和安全检查；前一门禁失败时先定位并记录，不跳过后续检查，也不把重复运行当成修复证据。部署或回滚只在用户授权和项目流程要求时执行，使用已验证的版本或工件和参数化输入，不把手工字符串直接拼入 Shell。

复杂架构、权限、数据迁移或其他高风险方案可增加一次有界反证检查：向独立审查者提供待审工件和验收约束，要求查找未声明假设、边界、耦合和失败路径；不把外部模型、固定循环或额外 CLI 设为默认要求，审查结论仍由主流程结合证据复核。

## 统一审查结果

每个问题使用以下格式：

~~~text
[级别] 问题标题
位置：文件:行号、类/方法、组件或接口
触发场景：什么输入、操作、状态或环境会触发问题
证据：导致问题的具体代码、配置、数据或执行结果
根因：导致问题发生的直接原因或机制
影响：可能造成的业务、数据、性能、稳定性或安全后果
建议：最小可行修复方向；必要时说明兼容性和回滚注意事项
处理状态：已修复、待确认、未处理或仅供参考
验证：修复后应执行的检查、测试或复现步骤
~~~

级别定义：

- `Blocker`：阻止构建、启动、发布，或造成明显数据破坏、严重安全风险。
- `High`：核心流程错误、越权、数据不一致、资源耗尽或高概率生产故障。
- `Medium`：特定输入或场景下失败，或存在可观的维护、性能和兼容性风险。
- `Low`：局部质量问题、可读性问题或低风险优化。
- `Info`：建议、观察项或需要业务确认的事项，不作为缺陷统计。

不要把个人编码偏好直接定性为问题；格式建议只有在项目规范、构建检查、可维护性或实际行为受到影响时才报告。

### 报告结尾

- 整份报告结尾只写一次「未覆盖项和已知风险」：本次未验证内容及其剩余风险，不在每个问题下重复。
- 小问题（`Low`、`Info`）可只写位置、证据、建议三项；`Blocker`、`High`、`Medium` 仍使用完整字段。

## 好发现与坏发现对照

以下示例为虚构的 Spring Boot 项目，仅用于说明写法。

坏发现：只有现象，没有入口、证据和验证方式，无法复核，也无法据此修复。

~~~text
[Medium] 存在 N+1，建议优化
~~~

好发现：写清入口、触发场景、证据、根因、影响、建议和验证。

~~~text
[Medium] 订单列表接口逐条查询明细，请求耗时随页大小线性增长
位置：OrderController#list -> OrderService#listOrders，OrderMapper.xml 中 selectItemsByOrderId
触发场景：GET /orders?size=100，每页订单都带明细
证据：listOrders 在 for 循环内调用 selectItemsByOrderId；开启 SQL 日志后 1 次请求执行 101 条查询
根因：明细在循环内逐条加载，没有按订单 ID 批量查询
影响：页大小为 100 时单次请求产生 101 次数据库往返，并发高时占满连接池
建议：改为 selectItemsByOrderIds 一次 in 查询后按订单 ID 分组组装；保持分页和排序语义不变
处理状态：待确认
验证：同参数请求的 SQL 条数降为 2；补充订单无明细、明细为空的接口测试
~~~

## 常规测试用例要求

只要用户要求测试、验收、回归，或改动影响接口结果、业务规则、状态流转和页面交互，默认同时提供常规测试用例。每条用例包含：

~~~text
用例编号
功能模块
测试类型
优先级
前置条件
测试数据
操作步骤
预期结果
清理与后置条件
~~~

至少考虑以下场景：

- 正常流程、最小值、最大值、空值和边界值。
- 非法输入、缺少参数、重复提交、重复消费和外部依赖失败。
- 未登录、无权限、跨用户或跨租户访问。
- 分页、筛选、排序、批量数据和空列表。
- 状态切换前后数据、接口响应和页面展示的一致性。
- 并发、超时、重试、幂等、回滚和部分失败。
- 浏览器兼容、响应式布局、键盘操作和错误页面。
- 回归场景：受影响功能的相邻入口和历史缺陷。

测试代码只有在用户要求或项目已有测试体系适合补充时生成。优先复用项目现有框架和测试工具，不为了生成示例而新增依赖；测试必须可重复、可隔离，并验证业务结果而不只验证方法被调用。

## 交付前检查

- 说明实际审查的文件、模块、入口和子 skill。
- 说明已验证的构建、静态检查、单元测试、接口测试或页面测试结果。
- 区分已修复、待确认、未覆盖和仅供参考的项目。
- 对数据库写入、外部接口、权限和页面交互说明关键边界与已知限制。
- 不把“页面能打开”“测试启动成功”当作业务验收完成。
