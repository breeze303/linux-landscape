#!/bin/sh

# 等待网络分配 IP (最多等 30 秒)
MAX_RETRIES=10
COUNT=0
while [ -z "$IP" ] && [ $COUNT -lt $MAX_RETRIES ]; do
	# 获取第一个非 lo (loopback) 的 IPv4 地址
	IP=$(ip -4 addr show scope global | grep inet | awk '{print $2}' | cut -d/ -f1 | head -n 1)
	if [ -z "$IP" ]; then
		sleep 3
		COUNT=$((COUNT+1))
	fi
done

# 如果还是没获取到，显示未知
if [ -z "$IP" ]; then
	IP="Unknown (No Network)"
fi

BANNER_TEXT="
\e[1;32m==============================================\e[0m
\e[1;32m      Landscape Router Network Available      \e[0m
\e[1;32m==============================================\e[0m
 IP Address : \e[1;36m${IP}\e[0m
 Web Panel  : \e[1;36mhttp://${IP}:6300 (if running)\e[0m
 SSH Port   : 22
\e[1;32m==============================================\e[0m
"

printf '%b' "$BANNER_TEXT" > /dev/tty1 2>/dev/null
printf '%b\n' "$BANNER_TEXT\nKernel \r on an \m (\l)" > /etc/issue
