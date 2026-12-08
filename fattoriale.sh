#!/usr/bin/env bash
#
# fattoriale.sh — calcola il fattoriale di un numero intero non negativo.
#
# Uso:
#   ./fattoriale.sh <numero>
#   ./fattoriale.sh          (chiede il numero in modo interattivo)
#
# Caratteristiche:
#   - Validazione rigorosa dell'input (solo cifre, nessun segno, niente
#     decimali, notazione esponenziale o caratteri speciali).
#   - Limite di sicurezza sul numero di cifre per evitare calcoli assurdi.
#   - Aritmetica a precisione arbitrary tramite `bc` (niente overflow 64-bit).
#
set -euo pipefail

# --- Configurazione -------------------------------------------------------

# Lunghezza massima (in cifre) del numero accettato.
# Oltre ~100 cifre il risultato di n! avrebbe migliaia di cifre e il calcolo
# diventerebbe inutilmente lento; il limite è una protezione contro input
# assurdi.
MAX_DIGITS=100

# Valore massimo accettato per n. n! cresce in modo estremo: oltre questo
# valore il calcolo richiede troppo tempo e viene rifiutato con un errore
# esplicito (anziché lasciare che lo script resti bloccato).
MAX_VALUE=10000

# --- Funzioni di supporto --------------------------------------------------

error() {
    echo "ERRORE: $*" >&2
    exit 1
}

info() {
    echo "$*"
}

# Controlla che `bc` sia disponibile (serve per l'aritmetica arbitrary).
check_dependencies() {
    if ! command -v bc >/dev/null 2>&1; then
        error "il programma 'bc' non è installato o non è nel PATH."
    fi
}

# Normalizza l'input:
#   - rimuove eventuali spazi bianchi iniziali/finali
#   - accetta solo una stringa di sole cifre (niente '-', '+', '.', ',', 'e',
#     apici, ecc.)
#   - rifiuta stringhe vuote e numeri con troppa cifre
#   - rimuove gli zeri iniziali (es. "007" -> "7", ma "0" resta "0")
validate_input() {
    local raw="$1"

    # Rimuove spazi iniziali/finali in modo sicuro (senza bashism non POSIX
    # sulle righe: usa parameter expansion).
    raw="${raw#"${raw%%[![:space:]]*}"}"
    raw="${raw%"${raw##*[![:space:]]}"}"

    if [ -z "$raw" ]; then
        error "l'input è vuoto: inserisci un numero intero non negativo."
    fi

    # Accetta SOLO cifre: se resta qualcosa di non numerico, rifiuta.
    # Il pattern è POSIX: niente estensioni bash come =~ con regex PCRE.
    if ! printf '%s' "$raw" | grep -Eq '^[0-9]+$'; then
        error "'$raw' non è un numero intero valido: ammesse solo cifre (0-9)."
    fi

    # Limite di sicurezza sul numero di cifre.
    if [ "${#raw}" -gt "$MAX_DIGITS" ]; then
        error "numero troppo lungo: massimo $MAX_DIGITS cifre (ricevute ${#raw})."
    fi

    # Rimuove gli zeri iniziali, ma mantiene un singolo "0".
    raw="$(printf '%s' "$raw" | sed -E 's/^0+([0-9])/\1/; s/^0+$//; s/^$/0/')"

    # Confronto con MAX_VALUE senza usare aritmetica bash (che overflowerebbe
    # con numeri grandi): prima la lunghezza, poi il confronto lessicografico.
    local max_len=${#MAX_VALUE}
    local raw_len=${#raw}
    if [ "$raw_len" -gt "$max_len" ] || { [ "$raw_len" -eq "$max_len" ] && [[ "$raw" > "$MAX_VALUE" ]]; }; then
        error "numero troppo grande: massimo ${MAX_VALUE} (ricevuto ${raw})."
    fi

    printf '%s' "$raw"
}

# Calcola il fattoriale usando bc (precisione arbitrary, niente overflow).
compute_factorial() {
    local n="$1"

    # Caso particolare: 0! = 1
    if [ "$n" = "0" ]; then
        echo "1"
        return 0
    fi

    # bc con scala=0 per avere un risultato intero senza virgola decimale.
    # Il ciclo è generato in modo esplicito per non appoggiarci a estensioni.
    echo "scale=0; f=1; for(i=1; i<=${n}; i=i+1) f=f*i; f" \
        | bc -q -l 2>/dev/null \
        || echo "scale=0; f=1; for(i=1; i<=${n}; i=i+1) f=f*i; f" | bc -q
}

# --- Flusso principale -----------------------------------------------------

main() {
    check_dependencies

    local input

    if [ "$#" -gt 1 ]; then
        error "troppi argomenti: usarne esattamente uno (o nessuno per l'inserimento interattivo)."
    elif [ "$#" -eq 1 ]; then
        input="$1"
    else
        # Modalità interattiva: legge da stdin.
        if [ ! -t 0 ]; then
            # Se lo stdin non è un terminale (es. pipe), lo leggiamo lo stesso.
            IFS= read -r input || input=""
        else
            printf 'Inserisci un numero intero non negativo: '
            IFS= read -r input
        fi
    fi

    # Se l'input è vuoto (es. Ctrl+D senza testo), lo chiediamo di nuovo una
    # volta sola in modalità interattiva; altrimenti errore.
    if [ -z "$input" ] && [ "$#" -eq 0 ] && [ -t 0 ]; then
        printf 'Inserisci un numero intero non negativo: '
        IFS= read -r input
    fi

    local n
    n="$(validate_input "$input")"

    info "Calcolo di ${n}! ..."

    local result
    result="$(compute_factorial "$n")"

    if [ -z "$result" ]; then
        error "il calcolo non è riuscito per il numero fornito."
    fi

    info "${n}! = ${result}"
}

main "$@"