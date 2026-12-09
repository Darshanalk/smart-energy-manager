FROM debian:bookworm-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends swi-prolog-nox \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY backend/ .
EXPOSE 10000
CMD ["swipl", "-q", "-s", "server.pl"]
