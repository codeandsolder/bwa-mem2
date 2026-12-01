#!/usr/bin/env bash
set -euo pipefail
binary="$(realpath "${1:-./bwa-mem2}")"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cd "$work"
reference=GCTACAGTGATCGTTACGCCGGTACCTAGCATACCGATGTCAGTACGTAGCCGTTGACATGCATCTGGATCAGCGTGTACAACGGCATAGTCTCAGTCGTCCGAATACCGATGGAGCTATGTCGTAGAGCTTACGGTAGTCAACGTGAGCAGATCGACATCAGGTCGCTGTAGATCCGATATGCTCGTAGCTACCTGAGCAGTCATG
read="${reference:50:80}"
printf '>synthetic\n%s\n' "$reference" > ref.fa
printf '@exact-read\n%s\n+\n%s\n' "$read" "$(printf '%80s' '' | tr ' ' I)" > reads.fq
"$binary" index ref.fa
"$binary" mem -t 1 ref.fa reads.fq > alignment.sam
awk -F '\t' '
  /^@/ { next }
  { count++; if ($1 != "exact-read" || $2 != 0 || $3 != "synthetic" || $4 != 51 || $6 != "80M" || $0 !~ /\tNM:i:0(\t|$)/) bad = 1 }
  END { if (count != 1 || bad) exit 1 }
' alignment.sam
