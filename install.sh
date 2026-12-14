#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "用法：$0 [--dry-run] [--update] [--] 專案目錄"
}
fail() { printf '錯誤：%s\n' "$*" >&2; exit 1; }
dry=0
update=0
while (( $# )); do
  case "$1" in
    --dry-run) dry=1 ;;
    --update) update=1 ;;
    -h|--help) usage; exit 0 ;;
    --) shift; break ;;
    -*) usage >&2; exit 2 ;;
    *) break ;;
  esac
  shift
done
if (( $# != 1 )) || [[ ! -d $1 ]]; then usage >&2; exit 2; fi

name=three-agent-workflow
src=$(dirname -- "$(realpath -- "${BASH_SOURCE[0]}")")/$name
root=$(realpath -e -- "$1")
[[ $root != / ]] || fail "不可安裝在系統根目錄"
dest=.agents/skills/$name
link=.claude/skills/$name
target=../../$dest
for f in SKILL.md PROJECT.md; do
  [[ -f $src/$f && -r $src/$f ]] || fail "缺少來源 $src/$f"
done
cd -- "$root"
# 在寫檔前檢查所有目的地，避免沿著既有連結寫到專案外。
for dir in .agents .agents/skills "$dest" .claude .claude/skills; do
  [[ ! -L $dir && ( ! -e $dir || -d $dir ) ]] || fail "目錄衝突：$dir"
done
for f in "$dest/SKILL.md" "$dest/PROJECT.md" AGENTS.md CLAUDE.md; do
  [[ ! -L $f && ( ! -e $f || ( -f $f && -r $f ) ) ]] || fail "檔案衝突：$f"
done
if [[ -L $link ]]; then
  [[ $(readlink -- "$link") == "$target" ]] || fail "既有連結指向其他位置：$link"
elif [[ -e $link ]]; then
  fail "已存在：$link"
fi
if [[ -f $dest/SKILL.md ]] && ! cmp -s "$src/SKILL.md" "$dest/SKILL.md"; then
  (( update )) || fail "技能內容不同。請先檢查差異，再用 --update 更新。"
fi

printf '目標：%s\n' "$root"
(( dry )) || mkdir -p -- "$dest" .claude/skills
for f in SKILL.md PROJECT.md; do
  if [[ -f $dest/$f ]]; then
    if [[ $f == PROJECT.md ]] || cmp -s "$src/$f" "$dest/$f"; then continue; fi
    echo "備份並更新 $dest/$f"
    if (( ! dry )); then
      backup=$(mktemp -- "$dest/$f.bak.XXXXXX")
      cp -- "$dest/$f" "$backup"
      echo "備份：$backup"
    fi
  else
    echo "新增 $dest/$f"
  fi
  if (( ! dry )); then
    tmp=$(mktemp -- "$dest/.install.XXXXXX")
    install -m 0644 -- "$src/$f" "$tmp"
    mv -T -- "$tmp" "$dest/$f"
  fi
done
if [[ ! -L $link ]]; then
  echo "建立 $link → $target"
  (( dry )) || ln -s -- "$target" "$link"
fi

append_once() {
  local file=$1 needle=$2 line=$3
  if [[ -f $file ]] && grep -Fq -- "$needle" "$file"; then return 0; fi
  echo "補入 $file 的技能入口"
  if (( ! dry )); then
    if [[ -s $file ]]; then printf '\n\n' >>"$file"; fi
    printf '%s\n' "$line" >>"$file"
  fi
}
append_once AGENTS.md "$dest/SKILL.md" "進行審查、派工、實作與交付前，請載入 [$name]($dest/SKILL.md) 並讀取同目錄的 PROJECT.md。"
append_once CLAUDE.md '@AGENTS.md' '@AGENTS.md'
echo "請檢查 $dest/PROJECT.md 與專案指令。"
