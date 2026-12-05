#!/bin/bash
#SBATCH --job-name=qc_trim
#SBATCH --partition=short
#SBATCH --cpus-per-task=8
#SBATCH --mem=16G
#SBATCH --time=03:00:00
#SBATCH --output=slurm/logs/qc_trim_%j.out
#SBATCH --error=slurm/logs/qc_trim_%j.err

set -eo pipefail

eval "$(/shared/EL9/explorer/miniconda3/24.11.1/miniconda3/bin/conda shell.bash hook)"
conda activate giab-chr20

READS=/scratch/$USER/giab-chr20/reads
QC=/scratch/$USER/giab-chr20/qc
mkdir -p "$QC/fastqc_raw" "$QC/fastqc_trimmed" "$QC/fastp"

echo "Start: $(date)"
fastqc --version
fastp --version
multiqc --version

echo "== FastQC raw =="
fastqc -t 2 --outdir "$QC/fastqc_raw" \
  "$READS/HG002_chr20_R1.fastq.gz" "$READS/HG002_chr20_R2.fastq.gz"

echo "== fastp =="
fastp \
  -i "$READS/HG002_chr20_R1.fastq.gz" -I "$READS/HG002_chr20_R2.fastq.gz" \
  -o "$READS/HG002_chr20_R1.trimmed.fastq.gz" -O "$READS/HG002_chr20_R2.trimmed.fastq.gz" \
  --detect_adapter_for_pe \
  -w 8 \
  -j "$QC/fastp/HG002_chr20.fastp.json" \
  -h "$QC/fastp/HG002_chr20.fastp.html"

echo "== FastQC trimmed =="
fastqc -t 2 --outdir "$QC/fastqc_trimmed" \
  "$READS/HG002_chr20_R1.trimmed.fastq.gz" "$READS/HG002_chr20_R2.trimmed.fastq.gz"

echo "== MultiQC =="
multiqc -f -o "$QC/multiqc" "$QC"

echo "End: $(date)"
