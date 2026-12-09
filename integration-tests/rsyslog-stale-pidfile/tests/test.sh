#!/bin/sh
set -e

# rsyslogd leaves its pidfile in /var/run/ when it is killed, and by the next start of the container
# the pid in it may belong to another process. PID 1 always exists, so it stands in for that case.
echo 1 > /var/run/rsyslogd.pid

# supervisord reports both outcomes itself, so wait for its line instead of polling for the process:
# RUNNING once rsyslogd has stayed up for startsecs, FATAL once it has given up starting it.
mkfifo /tmp/supervisord.out
/scripts/run.sh > /tmp/supervisord.out 2>&1 &

while IFS= read -r line; do
	printf '%s\n' "$line"
	case "$line" in
		*"success: rsyslog entered RUNNING state"*)
			exit 0
			;;
		*"gave up: rsyslog entered FATAL state"*)
			echo "rsyslogd did not start while /var/run/rsyslogd.pid names a live pid!" >&2
			exit 1
			;;
	esac
done < /tmp/supervisord.out

echo "supervisord ended before rsyslogd was up!" >&2
exit 1
