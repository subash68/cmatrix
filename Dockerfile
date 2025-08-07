FROM alpine as cmatrixbuilder

LABEL org.containers.image.author="Subash Chandra Bose" \
      org.containers.image.description="Container from abishekvashok/cmatrix"

WORKDIR cmatrix

RUN apk update --no-cache && \
    apk add git autoconf automake alpine-sdk ncurses-dev ncurses-static && \ 
    git clone https://github.com/spurin/cmatrix.git . && \
    autoreconf -i && \ 
    mkdir -p /usr/lib/kdb/consolefonts /usr/share/consolefonts && \
    ./configure LDFLAGS="-static" && \
    make

FROM alpine

LABEL org.containers.image.author="Subash Chandra Bose" \
      org.containers.image.description="Container from abishekvashok/cmatrix"

RUN apk update --no-cache && \ 
    apk add ncurses-terminfo-base && \
    adduser -g "Thomas A. Anderson" -s /usr/sbin/nologin -D -H neo

COPY --from=cmatrixbuilder cmatrix/cmatrix /cmatrix

USER neo

ENTRYPOINT ["./cmatrix"]

CMD ["-b"]
