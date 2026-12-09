FROM golang:1.27-alpine AS builder
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /out/checkin ./cmd/api

FROM gcr.io/distroless/static-debian12:nonroot AS prod
COPY --from=builder --chown=nonroot:nonroot /out/checkin /checkin
USER nonroot
EXPOSE 4007
HEALTHCHECK --interval=10s --timeout=3s --retries=5 CMD ["/checkin", "--healthcheck"]
ENTRYPOINT ["/checkin"]
