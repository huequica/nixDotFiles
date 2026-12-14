#!/usr/bin/env bash
# Usage: flake-lock-diff.sh <old flake.lock> <new flake.lock>
# root の直接 input について、変更前後のリビジョンを Markdown の表で出力する
set -euo pipefail

jq -rn --slurpfile old "$1" --slurpfile new "$2" '
  # follows (配列形式の参照) を辿ってノード名に解決する
  def resolve($lock; $ref):
    if ($ref | type) == "string" then $ref
    else reduce $ref[] as $seg ("root"; resolve($lock; $lock.nodes[.].inputs[$seg]))
    end;

  def direct_inputs($lock):
    $lock.nodes.root.inputs
    | with_entries(.value = $lock.nodes[resolve($lock; .value)].locked);

  def source:
    if .type == "github" then "\(.owner)/\(.repo)"
    else (.url // .path // .type)
    end;

  def rev:
    if .rev then
      "`\(.rev[0:7])`" + (if .lastModified then " (\(.lastModified | strftime("%Y-%m-%d")))" else "" end)
    else "`\(.narHash[7:19])`"
    end;

  def compare($o; $n):
    if $o.type == "github" and $n.type == "github"
       and $o.owner == $n.owner and $o.repo == $n.repo and $o.rev and $n.rev
    then "[compare](https://github.com/\($n.owner)/\($n.repo)/compare/\($o.rev)...\($n.rev))"
    else "-"
    end;

  direct_inputs($old[0]) as $o
  | direct_inputs($new[0]) as $n
  | ([$o, $n] | map(keys) | add | unique) as $names
  | [ $names[] | select($o[.] != null and $n[.] != null and $o[.].narHash != $n[.].narHash) ] as $changed
  | [ $names[] | select($o[.] == null) ] as $added
  | [ $names[] | select($n[.] == null) ] as $removed
  | [ $names[] | select($o[.] != null and $n[.] != null and $o[.].narHash == $n[.].narHash) ] as $unchanged
  | (
      "## 更新された input (\($changed | length) 件)",
      "",
      if ($changed | length) == 0 then "なし"
      else
        "| input | source | 変更前 | 変更後 | 差分 |",
        "| --- | --- | --- | --- | --- |",
        ($changed[] as $k
          | "| `\($k)` | \($n[$k] | source) | \($o[$k] | rev) | \($n[$k] | rev) | \(compare($o[$k]; $n[$k])) |")
      end,
      if ($added | length) > 0 then
        "", "## 追加された input", "",
        ($added[] as $k | "- `\($k)`: \($n[$k] | source) \($n[$k] | rev)")
      else empty end,
      if ($removed | length) > 0 then
        "", "## 削除された input", "",
        ($removed[] as $k | "- `\($k)`: \($o[$k] | source) \($o[$k] | rev)")
      else empty end,
      "",
      "## 更新なし (\($unchanged | length) 件)",
      "",
      (if ($unchanged | length) == 0 then "なし" else ($unchanged | map("`\(.)`") | join(", ")) end)
    )
'
