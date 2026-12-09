#!/bin/sh
set -e
set -x

# rsyslogd leaves its pidfile in /var/run/ when it is killed, and by the next start of the container
# the pid in it may belong to another process. PID 1 always exists, so it stands in for that case.
echo 1 > /var/run/rsyslogd.pid

/scripts/run.sh &

# rsyslogd must start and stay up (supervisord's startsecs is 2).
i=0
while true; do
	pid="$(pgrep -x rsyslogd || true)"
	if [ -n "$pid" ]; then
		sleep 3
		if kill -0 "$pid" 2>/dev/null; then
			exit 0
		fi
	fi
	i=$((i + 1))
	if [ "$i" -gt 30 ]; then
		echo "rsyslogd did not start while /var/run/rsyslogd.pid names a live pid!" >&2
		exit 1
	fi
	sleep 1
done
