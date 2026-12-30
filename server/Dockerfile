# The sync server as an image: one program, the certificates that https needs,
# and a folder for the data. Build it from this folder:
#   docker build -t niman-server .
FROM --platform=${BUILDPLATFORM:-linux/amd64} golang:1.27-bookworm AS build
ARG TARGETOS TARGETARCH VERSION=dev
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH \
      go build -trimpath -ldflags "-s -w -X main.version=$VERSION" -o /out/niman-server . \
 && mkdir -p /out/data /out/tmp

FROM scratch
COPY --from=build /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/
COPY --from=build --chown=65532:65532 /out/ /
USER 65532:65532
ENV NIMAN_DATA=/data
VOLUME /data
EXPOSE 8484
HEALTHCHECK --interval=1m --timeout=10s --start-period=10s CMD ["/niman-server", "health"]
ENTRYPOINT ["/niman-server"]
