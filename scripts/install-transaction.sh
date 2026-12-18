#!/usr/bin/env bash

# 两种安装共用文件级撤销记录，避免还原整棵目录时覆盖无关文件。
install_paths=()
install_dirs=()
install_lock=''
install_complete=0

check_install_path() {
  local path="$1" parent
  if [[ -L "$path" || ( -e "$path" && ! -f "$path" ) ]]; then
    echo "安装目标不是普通文件：$path" >&2
    return 1
  fi
  parent="${path%/*}"
  while [[ -n "$parent" && "$parent" != "$path" ]]; do
    if [[ -L "$parent" || ( -e "$parent" && ! -d "$parent" ) ]]; then
      echo "安装目标父目录无效：$parent" >&2
      return 1
    fi
    [[ "$parent" != "$install_root" ]] || break
    path="$parent"
    parent="${path%/*}"
  done
}

ensure_install_dir() {
  local dir="$1"
  [[ -d "$dir" ]] && return 0
  if [[ "$dir" == */* && -n "${dir%/*}" ]]; then
    ensure_install_dir "${dir%/*}"
  fi
  mkdir "$dir"
  install_dirs+=("$dir")
}

begin_install() {
  local root="$1"
  ensure_install_dir "$root"
  if ! mkdir "$root/.fullstack-quality-kit.install.lock"; then
    echo '无法取得安装锁，请检查并发安装或残留锁。' >&2
    exit 1
  fi
  install_lock="$root/.fullstack-quality-kit.install.lock"
  mkdir "$stage_dir/undo"
  save_install_file "$MANIFEST"
}

save_install_file() {
  local path="$1" index=${#install_paths[@]}
  check_install_path "$path"
  if [[ -f "$path" ]]; then
    cp -p "$path" "$stage_dir/undo/$index"
  fi
  install_paths+=("$path")
}

finish_install() {
  local status="${1:-$?}" index path backup failed=0
  set +e
  if [[ "$install_complete" -eq 0 ]]; then
    for ((index=${#install_paths[@]}-1; index>=0; index--)); do
      path="${install_paths[index]}"
      backup="$stage_dir/undo/$index"
      if ! check_install_path "$path"; then
        failed=1
      elif [[ -f "$backup" ]]; then
        mkdir -p "$(dirname "$path")" && cp -p "$backup" "$path" || failed=1
      else
        rm -f -- "$path" || failed=1
      fi
    done
  fi
  [[ -z "$install_lock" ]] || rmdir "$install_lock"
  if [[ "$install_complete" -eq 0 ]]; then
    for ((index=${#install_dirs[@]}-1; index>=0; index--)); do
      rmdir "${install_dirs[index]}" 2>/dev/null
    done
  fi
  if [[ "$failed" -ne 0 ]]; then
    echo "回滚未完成，保留恢复文件：$stage_dir/undo" >&2
    printf '%s\n' "${install_paths[@]}" > "$stage_dir/paths"
    exit 1
  fi
  rm -rf "$stage_dir"
  exit "$status"
}
