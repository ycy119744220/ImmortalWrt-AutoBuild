#!/usr/bin/env bash
# 收集产物：把编译出的 ext4-combined-efi 镜像放进 release 目录
# 用法: collect.sh <版本号> <输出目录>
#
# 2027-01-01 起只发布单一镜像（出厂默认配置），不再产出 preconfigured 预配置版，
# make_preconfigured.sh 与 files/preconfigured 已一并删除。
# 这里只认 openwrt/bin/targets/x86/64 下的 *-ext4-combined-efi.img.gz。
set -euo pipefail

V=${1:?用法: collect.sh <版本号> <输出目录>}
OUT=${2:?}
BIN=openwrt/bin/targets/x86/64

mkdir -p "$OUT"
# 清掉上一轮残留的镜像，避免把旧版本一起发出去
rm -f "$OUT"/*.img.gz

echo "==> $BIN 下的产物"
ls -lh "$BIN" || true

src=$(ls -1 "$BIN"/*-ext4-combined-efi.img.gz 2>/dev/null | head -1 || true)
[ -n "$src" ] || { echo "!! 找不到镜像（*-ext4-combined-efi.img.gz）"; exit 1; }

base=$(basename "$src")
cp -f "$src" "$OUT/$base"
echo "==> 镜像: $base"

# 完整性 + 体积下限
gzip -t "$OUT/$base" || { echo "!! gzip 损坏: $OUT/$base"; exit 1; }
sz=$(stat -c '%s' "$OUT/$base")
[ "$sz" -gt 50000000 ] || { echo "!! $base 体积异常: $sz"; exit 1; }
printf '    %-64s %s\n' "$base" "$(du -h "$OUT/$base" | cut -f1)"

echo "==> 发布目录内容"
ls -l "$OUT"
echo "==> Release tag 建议: $V"
