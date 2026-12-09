#!/usr/bin/env bats

# Print the Dockerfile's CMD instruction
dockerfile_cmd() {
	grep -E '^CMD[[:space:]]' /code/Dockerfile
}

@test "Dockerfile CMD starts run.sh without a shell in between" {
	local cmd="$(dockerfile_cmd)"
	echo "CMD instruction: ${cmd}"

	# Through "/bin/sh -c", dash (Debian, Ubuntu) stays between tini and supervisord: `docker stop` then ends
	# only the shell, and supervisord never gets to stop its programs.
	[[ "${cmd}" =~ ^CMD[[:space:]]+\[[[:space:]]*\"/scripts/run\.sh\" ]]
}
