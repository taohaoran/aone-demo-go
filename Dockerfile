FROM golang:1.25-alpine AS builder
WORKDIR /src
COPY go.mod ./
COPY . .
RUN go test -v ./... && CGO_ENABLED=0 go build -trimpath -o /out/app .

FROM alpine:3.21
RUN addgroup -g 10001 appgroup && adduser -D -u 10001 -G appgroup -s /sbin/nologin appuser
WORKDIR /app
COPY --from=builder --chown=10001:10001 /out/app /app/app
ENV PORT=8080
USER 10001:10001
EXPOSE 8080
ENTRYPOINT ["/app/app"]
