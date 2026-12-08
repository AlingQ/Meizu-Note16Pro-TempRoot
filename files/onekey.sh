#!/system/bin/sh
# 重启后一键恢复临时 root —— MEIZU Note 16 Pro / 6.1.112-android14-11-maybe-dirty
# 用法： ./rish -c 'sh /sdcard/Download/timerroot/onekey.sh'
D=/data/local/tmp/tr
CONF=$D/timer.conf
echo "[*] 内核: $(uname -r)"
case "$(uname -r)" in
  6.1.112-android14-11-maybe-dirty) ;;
  *) echo "[!] 内核串不匹配，停止"; exit 2 ;;
esac
[ -x "$D/timer" ] || { echo "[-] 缺 $D/timer"; exit 1; }
[ -f "$CONF" ]    || { echo "[-] 缺 $CONF"; exit 1; }
if toybox setsid true 2>/dev/null; then
  echo "[*] setsid 可用：后台运行"
  toybox setsid "$D/timer" --conf "$CONF" fake > "$D/timer.log" 2>&1 < /dev/null &
  i=0; while [ $i -lt 45 ]; do sleep 1; toybox grep -q 'rootd] listening' "$D/timer.log" 2>/dev/null && break; i=$((i+1)); done
  echo "--- 关键日志:"; toybox grep -E 'base\] made|child report|rootd\] listening|ksu\] rc=' "$D/timer.log" | toybox tail -n 8
  echo "--- 验证:"; "$D/timer" rootd id 2>&1
else
  echo "[!] 无 setsid：留在本终端别关，另开会话验证"
  "$D/timer" --conf "$CONF" fake > "$D/timer.log" 2>&1
fi
