FROM debian:stable-slim

RUN apt-get update && \
	apt-get install -y --no-install-recommends \
		natpmpc curl && \
	rm -rf /var/lib/apt/lists/*

COPY natpmpc-entry.sh /natpmpc-entry.sh
RUN chmod +x /natpmpc-entry.sh

CMD ["/natpmpc-entry.sh"]