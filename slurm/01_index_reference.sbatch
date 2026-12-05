#!/bin/bash
#SBATCH --job-name=ref_index
#SBATCH --partition=short
#SBATCH --cpus-per-task=1
#SBATCH --mem=16G
#SBATCH --time=04:00:00
#SBATCH --output=slurm/logs/ref_index_%j.out
#SBATCH --error=slurm/logs/ref_index_%j.err

# Stop at the first error instead of carrying on
set -eo pipefail

eval "$(/shared/EL9/explorer/miniconda3/24.11.1/miniconda3/bin/conda shell.bash hook)"
conda activate giab-chr20

REF_DIR=/scratch/$USER/giab-chr20/reference
REF=$REF_DIR/GCA_000001405.15_GRCh38_no_alt_analysis_set.fna
cd "$REF_DIR"

echo "Start: $(date)"
samtools --version | head -1
bwa 2>&1 | grep Version
gatk --version | grep GATK

echo "== samtools faidx =="
samtools faidx "$REF"

echo "== CreateSequenceDictionary =="
gatk CreateSequenceDictionary -R "$REF" -O "${REF%.fna}.dict"

echo "== bwa index =="
bwa index "$REF"

ls -lh "$REF_DIR"
echo "End: $(date)"
