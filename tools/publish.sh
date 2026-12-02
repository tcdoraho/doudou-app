#!/bin/bash
# 發佈新版豆豆 Android：把 APK 放進 apk/，改 update.txt，推上 GitHub。
# 用法：tools/publish.sh 15 /mnt/project-files/doudou-android/doudou_android_v15.apk "這一版的說明"
set -e
V=$1; APK=$2; NOTE=$3
[ -n "$V" ] && [ -f "$APK" ] && [ -n "$NOTE" ] || { echo "用法：$0 <版本數字> <apk 路徑> <說明>"; exit 1; }
cd "$(dirname "$0")/.."
GOT=$(aapt dump badging "$APK" | sed -n "s/.*versionCode='\([0-9]*\)'.*/\1/p")
[ "$GOT" = "$V" ] || { echo "APK 裡的 versionCode 是 $GOT，不是 $V"; exit 1; }
cp "$APK" apk/doudou_android_v$V.apk
PING=$(grep '^回報：' update.txt || true)   # v19：保留匿名回報的網址
printf '版本：%s\n下載：https://raw.githubusercontent.com/tcdoraho/doudou-app/main/apk/doudou_android_v%s.apk\n說明：%s\n' "$V" "$V" "$NOTE" > update.txt
[ -n "$PING" ] && echo "$PING" >> update.txt
git add apk/doudou_android_v$V.apk update.txt
git commit -m "發佈 v$V：$NOTE"
git push -u origin main
echo "完成：v$V 已發佈，大家打開 App 就會跳更新"
