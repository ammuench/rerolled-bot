# Build: pure-Go binary (libsql-client-go talks to Turso over HTTP, no cgo needed)
FROM golang:1.24-alpine AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /out/rerolled-bot .

# Runtime: distroless static ships CA certs, runs as nonroot
FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build /out/rerolled-bot /rerolled-bot
# Required env: DISCORD_BOT_KEY, GUILD_ID, TURSO_DATABASE_URL, TURSO_AUTH_TOKEN
ENTRYPOINT ["/rerolled-bot"]
