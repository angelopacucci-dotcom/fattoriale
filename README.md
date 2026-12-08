# Fattoriale

Script bash che calcola il fattoriale di un numero intero non negativo, con
validazione rigorosa dell'input e aritmetica a precisione arbitrary (`bc`).

## Requisiti

- Bash
- `bc`
- Podman (solo per l'uso containerizzato)

## Uso locale

```bash
./fattoriale.sh 25
# 25! = 15511210043330985984000000

./fattoriale.sh        # modalità interattiva
echo 6 | ./fattoriale.sh
```

## Uso con Podman

```bash
podman build -t fattoriale .

podman run --rm -i fattoriale 25
# Calcolo di 25! ...
# 25! = 15511210043330985984000000

echo 6 | podman run --rm -i fattoriale
```

## Validazione dell'input

| Input          | Risultato                          |
|----------------|------------------------------------|
| `5`            | `120`                              |
| `0`            | `1` (per definizione `0! = 1`)     |
| `-5`           | rifiutato (solo cifre ammesse)     |
| `3.14`         | rifiutato (solo interi)            |
| `abc`, vuoto   | rifiutato                          |
| `007`          | normalizzato a `7`                 |
| ` 42 `         | spazi rimossi automaticamente      |
| `> 10000`      | rifiutato (limite di sicurezza)     |

## Note tecniche

- Nessun overflow 64-bit: il calcolo usa `bc` con precisione arbitrary.
- `set -euo pipefail` per fallimenti non silenziosi.
- L'immagine container è minima (Alpine) e gira come utente non-root.