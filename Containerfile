# Immagine minima per fattoriale.sh
# Build:  podman build -t fattoriale .
# Uso:    podman run --rm -i fattoriale 25
#         echo 6 | podman run --rm -i fattoriale

FROM docker.io/library/alpine:3.20

# bash per lo script, bc per l'aritmetica a precisione arbitrary
RUN apk add --no-cache bash bc

WORKDIR /app

COPY fattoriale.sh /app/fattoriale.sh

# Utente non-root (best practice per le immagini container)
RUN chmod 755 /app/fattoriale.sh \
    && adduser -D -u 1001 appuser \
    && chown -R appuser:appuser /app

USER appuser

ENTRYPOINT ["/app/fattoriale.sh"]