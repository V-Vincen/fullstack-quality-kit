#!/usr/bin/env bash

# 安装前核对主入口和规范文件，避免将残缺源码当成需要清理旧文件的新版本。
check_development_rules() {
  local root="$1"
  local entry="$root/skills/fullstack-review/SKILL.md"
  local domain relative file
  for domain in common java springboot frontend data-access database security; do
    relative="rules/development/$domain.md"
    if [[ ! -f "$root/$relative" ]]; then
      echo "开发规范缺失：$relative" >&2
      return 1
    fi
  done
  for file in "$root"/rules/development/*.md; do
    relative="${file#"$root"/}"
    if [[ -L "$file" || ! -f "$file" || ! -s "$file" ]] ||
       ! grep -qF "\`$relative\`" "$entry"; then
      echo "开发规范无效或未路由：$relative" >&2
      return 1
    fi
  done
  # 逐行核对触发条件和文件名，防止两个文件互换后仍通过存在性检查。
  if ! awk -F '[|]' '
    BEGIN {
      expected["Java 源码及 Java 项目自定义 YAML"]="java"
      expected["Java Web 控制器、Spring Boot 配置、Bean、事务或消息"]="springboot"
      expected["HTML、CSS、JS、TS、Vue、React 及组件状态"]="frontend"
      expected["Mapper、Repository、ORM、JDBC 或查询构造"]="data-access"
      expected["SQL、表结构、索引、并发写入或迁移"]="database"
      expected["身份、权限、外部输入、敏感信息、外部调用或安全配置"]="security"
    }
    /^## / { active=($0=="## 开发规范") }
    active && /首次写入前读取 `rules\/development\/common.md`/ { common++ }
    active && /^\| / && $2!=" 触发条件 " {
      label=$2
      gsub(/^ +| +$/, "", label)
      if (!(label in expected) || $3!=" `rules/development/" expected[label] ".md` " || NF!=4) bad=1
      seen[label]++
    }
    END {
      for (label in expected) if (seen[label]!=1) bad=1
      exit (bad || common!=1)
    }
  ' "$entry"; then
    echo '开发规范触发条件与文件不匹配、重复或缺失' >&2
    return 1
  fi
  if ! grep -qF '首次写入前' "$root/rules/global-agents.block.md"; then
    echo '缺少开发前联动规则' >&2
    return 1
  fi
}

# 将规范随主技能一起交给现有预检、哈希登记和过期文件清理流程。
stage_skills() {
  local root="$1"
  local destination="$2"
  local rules="$destination/fullstack-review/rules"
  check_development_rules "$root" || return 1
  cp -R "$root/skills" "$destination"
  mkdir "$rules"
  mkdir "$rules/development"
  cp "$root"/rules/development/*.md "$rules/development/"
}
