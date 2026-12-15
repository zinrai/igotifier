FROM golang:1.27-trixie AS build

# Supplied by the release workflow. Without them a build reports itself as dev,
# which is what a build outside a release is.
ARG VERSION=dev
ARG COMMIT=none
ARG DATE=unknown

WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY *.go ./
RUN CGO_ENABLED=0 go build -trimpath \
    -ldflags="-s -w -X main.version=${VERSION} -X main.commit=${COMMIT} -X main.date=${DATE}" \
    -o /igotifier

# debian:trixie-slim, not scratch: an init container needs cp to hand the
# binary to the container it watches for, and -exec runs through sh. No
# ca-certificates: igotifier makes no network connections.
FROM debian:trixie-slim

RUN useradd --no-create-home --uid 10001 --user-group igotifier

COPY --from=build /igotifier /usr/local/bin/igotifier

USER igotifier

ENTRYPOINT ["/usr/local/bin/igotifier"]
CMD ["-version"]
