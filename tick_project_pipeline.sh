#!/bin/bash

set -e

echo "================================================="
echo "START OF PIPELINE - TICK MICROBIOME PROJECT"
echo "WORKDIR: $(pwd)"
echo "================================================="


echo "[1/16] Creating folder structure..."

mkdir -p bioprojects/PRJNA1100935/fastq_output
mkdir -p bioprojects/PRJNA1098064/fastq_output

mkdir -p reduced_fastq/PRJNA1100935
mkdir -p reduced_fastq/PRJNA1098064

mkdir -p demux
mkdir -p dada2
mkdir -p phylogeny

mkdir -p beta_diversity/microplus
mkdir -p beta_diversity/anatolicum

mkdir -p taxonomy
mkdir -p taxonomy/exported_seqs

echo "✔ Structure created"


echo "[2/16] Converting SRA to FASTQ..."

for f in bioprojects/PRJNA1100935/*.sra; do
    echo "  -> PRJNA1100935: $f"
    fasterq-dump "$f" -e 4 -O bioprojects/PRJNA1100935/fastq_output
done

for f in bioprojects/PRJNA1098064/*.sra; do
    echo "  -> PRJNA1098064: $f"
    fasterq-dump "$f" -e 4 -O bioprojects/PRJNA1098064/fastq_output
done

echo "✔ SRA converted"


echo "[3/16] Reducing number of reads (subsampling)..."

for f in bioprojects/PRJNA1100935/fastq_output/*_1.fastq; do
    echo "  -> R1: $f"
    head -n 400000 "$f" > reduced_fastq/PRJNA1100935/$(basename "${f%.fastq}")_sub.fastq
done

for f in bioprojects/PRJNA1100935/fastq_output/*_2.fastq; do
    echo "  -> R2: $f"
    head -n 400000 "$f" > reduced_fastq/PRJNA1100935/$(basename "${f%.fastq}")_sub.fastq
done

for f in bioprojects/PRJNA1098064/fastq_output/*_1.fastq; do
    echo "  -> R1: $f"
    head -n 400000 "$f" > reduced_fastq/PRJNA1098064/$(basename "${f%.fastq}")_sub.fastq
done

for f in bioprojects/PRJNA1098064/fastq_output/*_2.fastq; do
    echo "  -> R2: $f"
    head -n 400000 "$f" > reduced_fastq/PRJNA1098064/$(basename "${f%.fastq}")_sub.fastq
done

echo "✔ Subsampling completed"


echo "[4/16] Converting to CASAVA format..."

cd reduced_fastq/PRJNA1100935

for f in *_1_sub.fastq; do
    base=$(echo "$f" | cut -d'_' -f1)
    echo "  -> R1 rename: $f"
    mv "$f" "${base}_S1_L001_R1_001.fastq"
done

for f in *_2_sub.fastq; do
    base=$(echo "$f" | cut -d'_' -f1)
    echo "  -> R2 rename: $f"
    mv "$f" "${base}_S1_L001_R2_001.fastq"
done

cd ../../

cd reduced_fastq/PRJNA1098064

for f in *_1_sub.fastq; do
    base=$(echo "$f" | cut -d'_' -f1)
    echo "  -> R1 rename: $f"
    mv "$f" "${base}_S1_L001_R1_001.fastq"
done

for f in *_2_sub.fastq; do
    base=$(echo "$f" | cut -d'_' -f1)
    echo "  -> R2 rename: $f"
    mv "$f" "${base}_S1_L001_R2_001.fastq"
done

cd ../../

echo "✔ CASAVA format ready"


echo "[5/16] Compressing to FASTQ..."

gzip reduced_fastq/PRJNA1100935/*.fastq
gzip reduced_fastq/PRJNA1098064/*.fastq

echo "✔ Compression completed"


echo "[6/16] QIIME2 import..."

conda run -n rachis-qiime2-2026.4 qiime tools import \
  --type 'SampleData[PairedEndSequencesWithQuality]' \
  --input-path reduced_fastq/PRJNA1100935 \
  --input-format CasavaOneEightSingleLanePerSampleDirFmt \
  --output-path demux/prjna1100935_demux.qza

conda run -n rachis-qiime2-2026.4 qiime tools import \
  --type 'SampleData[PairedEndSequencesWithQuality]' \
  --input-path reduced_fastq/PRJNA1098064 \
  --input-format CasavaOneEightSingleLanePerSampleDirFmt \
  --output-path demux/prjna1098064_demux.qza

echo "✔ Import completed"


echo "[7/16] Quality analysis..."

conda run -n rachis-qiime2-2026.4 qiime demux summarize \
  --i-data demux/prjna1100935_demux.qza \
  --o-visualization demux/prjna1100935_demux.qzv

conda run -n rachis-qiime2-2026.4 qiime demux summarize \
  --i-data demux/prjna1098064_demux.qza \
  --o-visualization demux/prjna1098064_demux.qzv

echo "✔ Analysis completed"


echo "[8/16] DADA2 denoising..."

conda run -n rachis-qiime2-2026.4 qiime dada2 denoise-paired \
  --i-demultiplexed-seqs demux/prjna1100935_demux.qza \
  --p-trunc-len-f 250 \
  --p-trunc-len-r 250 \
  --o-table dada2/table_prjna1100935.qza \
  --o-representative-sequences dada2/rep-seqs_prjna1100935.qza \
  --o-denoising-stats dada2/stats_prjna1100935.qza \
  --o-base-transition-stats dada2/base_transition_prjna1100935.qza

conda run -n rachis-qiime2-2026.4 qiime dada2 denoise-paired \
  --i-demultiplexed-seqs demux/prjna1098064_demux.qza \
  --p-trunc-len-f 250 \
  --p-trunc-len-r 250 \
  --o-table dada2/table_prjna1098064.qza \
  --o-representative-sequences dada2/rep-seqs_prjna1098064.qza \
  --o-denoising-stats dada2/stats_prjna1098064.qza \
  --o-base-transition-stats dada2/base_transition_prjna1098064.qza

echo "✔ DADA2 completed"


echo "[9/16] Merging of tables and sequences..."

conda run -n rachis-qiime2-2026.4 qiime feature-table merge \
  --i-tables dada2/table_prjna1100935.qza \
             dada2/table_prjna1098064.qza \
  --o-merged-table dada2/table_merged.qza

conda run -n rachis-qiime2-2026.4 qiime feature-table merge-seqs \
  --i-data dada2/rep-seqs_prjna1100935.qza \
  --i-data dada2/rep-seqs_prjna1098064.qza \
  --o-merged-data dada2/rep-seqs_merged.qza
  
echo "Exporting sequences to FASTA..."

rm -rf taxonomy/exported_seqs

conda run -n rachis-qiime2-2026.4 qiime tools export \
  --input-path dada2/rep-seqs_merged.qza \
  --output-path taxonomy/exported_seqs

echo "✔ Merge completed"


echo "[10/16] Creating phylogenetic tree..."

conda run -n rachis-qiime2-2026.4 qiime phylogeny align-to-tree-mafft-fasttree \
  --i-sequences dada2/rep-seqs_merged.qza \
  --o-alignment phylogeny/aligned.qza \
  --o-masked-alignment phylogeny/masked.qza \
  --o-tree phylogeny/unrooted.qza \
  --o-rooted-tree phylogeny/rooted.qza

echo "✔ Tree created"


echo "[11/16] Core diversity (merged)..."

rm -rf diversity_merged

conda run -n rachis-qiime2-2026.4 qiime diversity core-metrics-phylogenetic \
  --i-table dada2/table_merged.qza \
  --i-phylogeny phylogeny/rooted.qza \
  --p-sampling-depth 3300 \
  --m-metadata-file metadata.tsv \
  --output-dir diversity_merged

echo "✔ Core diversity completed"


echo "[12/16] Species separation..."

conda run -n rachis-qiime2-2026.4 qiime feature-table filter-samples \
  --i-table dada2/table_merged.qza \
  --m-metadata-file metadata.tsv \
  --p-where "[species]='R_microplus'" \
  --o-filtered-table dada2/table_microplus.qza

conda run -n rachis-qiime2-2026.4 qiime feature-table filter-samples \
  --i-table dada2/table_merged.qza \
  --m-metadata-file metadata.tsv \
  --p-where "[species]='H_anatolicum'" \
  --o-filtered-table dada2/table_anatolicum.qza

echo "✔ Filtering completed"


echo "[13/16] Creating diversity per species..."

rm -rf diversity_microplus
rm -rf diversity_anatolicum

conda run -n rachis-qiime2-2026.4 qiime diversity core-metrics-phylogenetic \
  --i-table dada2/table_microplus.qza \
  --i-phylogeny phylogeny/rooted.qza \
  --p-sampling-depth 3300 \
  --m-metadata-file metadata.tsv \
  --output-dir diversity_microplus

conda run -n rachis-qiime2-2026.4 qiime diversity core-metrics-phylogenetic \
  --i-table dada2/table_anatolicum.qza \
  --i-phylogeny phylogeny/rooted.qza \
  --p-sampling-depth 3300 \
  --m-metadata-file metadata.tsv \
  --output-dir diversity_anatolicum

echo "✔ Diversity per species completed"


echo "Generating Alpha Diversity plots..."

conda run -n rachis-qiime2-2026.4 qiime diversity alpha-group-significance \
  --i-alpha-diversity diversity_microplus/shannon_vector.qza \
  --m-metadata-file metadata.tsv \
  --o-visualization diversity_microplus/shannon_microplus.qzv

conda run -n rachis-qiime2-2026.4 qiime diversity alpha-group-significance \
  --i-alpha-diversity diversity_microplus/faith_pd_vector.qza \
  --m-metadata-file metadata.tsv \
  --o-visualization diversity_microplus/faith_microplus.qzv

conda run -n rachis-qiime2-2026.4 qiime diversity alpha-group-significance \
  --i-alpha-diversity diversity_anatolicum/shannon_vector.qza \
  --m-metadata-file metadata.tsv \
  --o-visualization diversity_anatolicum/shannon_anatolicum.qzv

conda run -n rachis-qiime2-2026.4 qiime diversity alpha-group-significance \
  --i-alpha-diversity diversity_anatolicum/faith_pd_vector.qza \
  --m-metadata-file metadata.tsv \
  --o-visualization diversity_anatolicum/faith_anatolicum.qzv

echo "✔ Alpha diversity completed"


echo "Generating Beta Diversity plots..."

conda run -n rachis-qiime2-2026.4 qiime diversity beta \
  --i-table dada2/table_microplus.qza \
  --p-metric braycurtis \
  --o-distance-matrix beta_diversity/microplus/microplus_bray.qza

conda run -n rachis-qiime2-2026.4 qiime diversity beta \
  --i-table dada2/table_anatolicum.qza \
  --p-metric braycurtis \
  --o-distance-matrix beta_diversity/anatolicum/anatolicum_bray.qza

conda run -n rachis-qiime2-2026.4 qiime diversity beta \
  --i-table dada2/table_microplus.qza \
  --p-metric jaccard \
  --o-distance-matrix beta_diversity/microplus/microplus_jaccard.qza

conda run -n rachis-qiime2-2026.4 qiime diversity beta \
  --i-table dada2/table_anatolicum.qza \
  --p-metric jaccard \
  --o-distance-matrix beta_diversity/anatolicum/anatolicum_jaccard.qza
  
conda run -n rachis-qiime2-2026.4 qiime diversity pcoa \
  --i-distance-matrix beta_diversity/microplus/microplus_bray.qza \
  --o-pcoa beta_diversity/microplus/microplus_bray_pcoa.qza

conda run -n rachis-qiime2-2026.4 qiime diversity pcoa \
  --i-distance-matrix beta_diversity/anatolicum/anatolicum_bray.qza \
  --o-pcoa beta_diversity/anatolicum/anatolicum_bray_pcoa.qza

conda run -n rachis-qiime2-2026.4 qiime diversity pcoa \
  --i-distance-matrix beta_diversity/microplus/microplus_jaccard.qza \
  --o-pcoa beta_diversity/microplus/microplus_jaccard_pcoa.qza

conda run -n rachis-qiime2-2026.4 qiime diversity pcoa \
  --i-distance-matrix beta_diversity/anatolicum/anatolicum_jaccard.qza \
  --o-pcoa beta_diversity/anatolicum/anatolicum_jaccard_pcoa.qza
  
conda run -n rachis-qiime2-2026.4 qiime emperor plot \
  --i-pcoa beta_diversity/microplus/microplus_bray_pcoa.qza \
  --m-metadata-file metadata.tsv \
  --o-visualization beta_diversity/microplus/microplus_bray.qzv

conda run -n rachis-qiime2-2026.4 qiime emperor plot \
  --i-pcoa beta_diversity/anatolicum/anatolicum_bray_pcoa.qza \
  --m-metadata-file metadata.tsv \
  --o-visualization beta_diversity/anatolicum/anatolicum_bray.qzv

conda run -n rachis-qiime2-2026.4 qiime emperor plot \
  --i-pcoa beta_diversity/microplus/microplus_jaccard_pcoa.qza \
  --m-metadata-file metadata.tsv \
  --o-visualization beta_diversity/microplus/microplus_jaccard.qzv

conda run -n rachis-qiime2-2026.4 qiime emperor plot \
  --i-pcoa beta_diversity/anatolicum/anatolicum_jaccard_pcoa.qza \
  --m-metadata-file metadata.tsv \
  --o-visualization beta_diversity/anatolicum/anatolicum_jaccard.qzv

echo "✔ Beta diversity completed"


echo "[14/16] Taxonomy..."

echo "A exportar rep-seqs para FASTA..."

conda run -n rachis-qiime2-2026.4 qiime tools export \
  --input-path dada2/rep-seqs_merged.qza \
  --output-path taxonomy/exported_seqs

conda run -n qiime2-2021.4 qiime tools import \
  --type 'FeatureData[Sequence]' \
  --input-path taxonomy/exported_seqs/dna-sequences.fasta \
  --output-path taxonomy/rep-seqs_merged_2021.qza

echo "A descarregar Greengenes classifier..."

wget -O taxonomy/gg-13-8-99-nb-classifier.qza \
https://data.qiime2.org/2021.4/common/gg-13-8-99-nb-classifier.qza

conda run -n qiime2-2021.4 qiime feature-classifier classify-sklearn \
   --i-classifier taxonomy/gg-13-8-99-nb-classifier.qza \
   --i-reads taxonomy/rep-seqs_merged_2021.qza \
   --o-classification taxonomy/taxonomy.qza

echo "✔ Taxonomy completed"


echo "[15/16] Taxonomic barplots..."

conda run -n rachis-qiime2-2026.4 qiime taxa barplot \
  --i-table dada2/table_microplus.qza \
  --i-taxonomy taxonomy/taxonomy.qza \
  --m-metadata-file metadata.tsv \
  --o-visualization taxonomy/taxa_barplot_microplus.qzv

conda run -n rachis-qiime2-2026.4 qiime taxa barplot \
  --i-table dada2/table_anatolicum.qza \
  --i-taxonomy taxonomy/taxonomy.qza \
  --m-metadata-file metadata.tsv \
  --o-visualization taxonomy/taxa_barplot_anatolicum.qzv

echo "✔ Barplots completed"


echo "[16/16] Organizing final results..."

mkdir -p results/figures/{demux,alpha_diversity,beta_diversity,taxonomy}
mkdir -p results/qza_outputs
mkdir -p results/phylogeny

cp demux/*.qzv results/figures/demux/ 2>/dev/null || true
cp diversity_*/*.qzv results/figures/alpha_diversity/ 2>/dev/null || true
cp taxonomy/*.qzv results/figures/taxonomy/ 2>/dev/null || true
cp phylogeny/*.qza results/phylogeny/ 2>/dev/null || true
cp dada2/*.qza results/qza_outputs/ 2>/dev/null || true
cp demux/*.qza results/qza_outputs/ 2>/dev/null || true

echo "================================================="
echo "PIPELINE COMPLETED SUCCESSFULLY"
echo "RESULTS IN /results"
echo "================================================="
