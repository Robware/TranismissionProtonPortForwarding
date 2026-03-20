#!/bin/bash

TRANSMISSION_HOST="${TRANSMISSION_HOST:-localhost}"
TRANSMISSION_PORT="${TRANSMISSION_PORT:-9091}"
TRANSMISSION_URL="http://${TRANSMISSION_HOST}:${TRANSMISSION_PORT}/transmission/rpc"

get_session_id() {
	curl -s -o /dev/null -D - "${TRANSMISSION_URL}" | grep -i "^x-transmission-session-id" | tr -d '\r\n' | awk -F': ' '{print $2}'
}

update_transmission_port() {
	local port=$1
	local session_id
	session_id=$(get_session_id)

	curl -s -X POST "${TRANSMISSION_URL}" \
		-H "X-Transmission-Session-Id: ${session_id}" \
		-H "Content-Type: application/json" \
		-d "{\"method\":\"session-set\",\"arguments\":{\"peer-port\":${port}}}" 
}

while true; do
	date
	udp_output=$(natpmpc -a 1 0 udp 60 -g 10.2.0.1) && \
	tcp_output=$(natpmpc -a 1 0 tcp 60 -g 10.2.0.1) || {
		echo -e "ERROR with natpmpc command \a"
		break
	}
	echo "$udp_output"
	echo "$tcp_output"

	udp_port=$(echo "$udp_output" | grep -oP 'Mapped public port \K[0-9]+(?= protocol UDP)')
	tcp_port=$(echo "$tcp_output" | grep -oP 'Mapped public port \K[0-9]+(?= protocol TCP)')

	[ -n "$udp_port" ] && echo "UDP port: $udp_port"
	[ -n "$tcp_port" ] && echo "TCP port: $tcp_port"

	if [ -n "$tcp_port" ]; then
		echo "Updating Transmission peer port to ${tcp_port}..."
		update_transmission_port "$tcp_port"
	fi

	sleep 45
done