# 🧬 Tick Microbiome Project Pipeline

This repository contains a complete and reproducible microbiome analysis pipeline for tick species using **QIIME2**, including SRA processing, feature table generation, taxonomic assignment, and diversity analyses.

---

## 📌 Project Objective

The goal of this pipeline is to compare the microbiomes of two tick species:

- *Rhipicephalus microplus*
- *Hyalomma anatolicum*

The analyses are based on the study:

> Abbasi, A. M., Nasir, S.  
> **"A comparative study of the microbiomes of the ticks *Rhipicephalus microplus* and *Hyalomma anatolicum*"**

---

## 📁 Project Structure

The repository should be organized as follows:

```text
tick_microbiome_project/
│
├── bioprojects/
│   ├── PRJNA1100935/
│   └── PRJNA1098064/
│
├── metadata.tsv
├── tick_project_pipeline.sh
├── LICENSE
└── README.md
```

The BioProject directories are intentionally provided empty. Due to GitHub file size limitations, the raw sequencing data is not included in this repository and must be downloaded separately before running the pipeline.

---

## ⬇️ Downloading the BioProject Data

Before running the pipeline, download the sequencing data associated with the following BioProjects:

* **PRJNA1100935** (*Rhipicephalus microplus*)
* **PRJNA1098064** (*Hyalomma anatolicum*)

The data can be downloaded using the SRA Toolkit:

```bash
prefetch PRJNA1100935
prefetch PRJNA1098064
```

After downloading, SRA Toolkit typically creates one directory for each SRR accession. For example:

```text
PRJNA1100935/
├── SRR28705026/
│   └── SRR28705026.sra
├── SRR28705027/
│   └── SRR28705027.sra
├── SRR28705028/
│   └── SRR28705028.sra
└── ...
```

For the pipeline to work correctly, the `.sra` files must be moved from the accession-specific folders into the corresponding BioProject directory within this repository.

Example:

```text
tick_microbiome_project/
│
├── bioprojects/
│   ├── PRJNA1100935/
│   │   ├── SRR28705026.sra
│   │   ├── SRR28705027.sra
│   │   ├── SRR28705028.sra
│   │   └── ...
│   │
│   └── PRJNA1098064/
│       ├── SRR28600853.sra
│       ├── SRR28600854.sra
│       ├── SRR28600855.sra
│       └── ...
│
├── metadata.tsv
├── tick_project_pipeline.sh
└── README.md
```

The pipeline expects all `.sra` files to be located directly inside each BioProject directory. Files that remain inside the accession-specific folders created by `prefetch` will not be detected by the script.

---

## 🚀 Running the Pipeline

After downloading and organizing the SRA files, run the pipeline from the project root directory:

```bash
bash tick_project_pipeline.sh
```

or make the script executable:

```bash
chmod +x tick_project_pipeline.sh
./tick_project_pipeline.sh
```

The script must always be executed from the `tick_microbiome_project` directory.
After execution, additional directories are created automatically:

```text
reduced_fastq/
demux/
dada2/
phylogeny/
taxonomy/
beta_diversity/
results/
```

---

## ⚙️ Requirements

Before running the pipeline, ensure you have:

- Conda installed
- QIIME2 environments:
  - `rachis-qiime2-2026.4`
  - `qiime2-2021.4`
- SRA Toolkit installed:
  - `fasterq-dump`
- Bash shell (Linux / WSL / macOS)

---

## 🚀 How to Run the Pipeline

Run the script from the main project directory:

```bash
bash tick_project_pipeline.sh
```

Or make it executable:

```bash
chmod +x tick_project_pipeline.sh
./tick_project_pipeline.sh
```

---

## 🧪 What the Pipeline Does

### 1. Project setup
Creates all required directories for processing and outputs.

### 2. SRA → FASTQ conversion
Converts `.sra` files into FASTQ format using `fasterq-dump`.

### 3. Subsampling
Reduces read depth to decrease computational load and memory usage.

### 4. CASAVA formatting
Renames FASTQ files into QIIME2-compatible format:

```text
S1_L001_R1_001.fastq
S1_L001_R2_001.fastq
```

### 5. Compression
Compresses FASTQ files into `.gz` format.

### 6. QIIME2 import
Imports data as:

```text
SampleData[PairedEndSequencesWithQuality]
```

### 7. Quality control (DEMUX)
Generates interactive `.qzv` visualizations for sequence quality assessment.

### 8. DADA2 denoising
Performs:

- Error correction  
- ASV generation  
- Feature table construction  
- Representative sequences extraction  

### 9. Dataset merging
Combines:

- Feature tables  
- Representative sequences  

### 10. FASTA export
Exports representative sequences for taxonomic classification.

### 11. Phylogenetic tree construction
Builds a phylogenetic tree using:

- MAFFT alignment  
- FastTree  

### 12. Core diversity analysis
Computes diversity metrics including:

- Shannon diversity  
- Faith’s Phylogenetic Diversity  
- Observed features  
- UniFrac distances  
- Bray-Curtis dissimilarity  
- Jaccard distance  

### 13. Species-based filtering
Separates datasets into:

- *Rhipicephalus microplus*
- *Hyalomma anatolicum*

### 14. Per-species diversity analysis
Re-runs diversity metrics for each species separately.

### 15. Taxonomic classification (QIIME2 2021.4)

- Exports sequences  
- Uses Greengenes 13_8 classifier  
- Assigns taxonomy  

### 16. Taxonomic barplots
Generates comparative taxonomic abundance plots between species.

### 17. Final outputs organization

All results are structured in:

```text
results/
├── figures/
├── phylogeny/
└── qza_outputs/
```

---

## 📊 Output Files

The pipeline generates:

- `.qzv` → interactive QIIME2 visualizations  
- `.qza` → QIIME2 artifacts  
- Phylogenetic trees  
- Alpha and beta diversity plots  
- Taxonomic barplots  

---

## ⚠️ Important Notes

- The pipeline must be run from the project root directory  
- SRA files must already be downloaded into the correct folders  
- A valid `metadata.tsv` file is required  

Minimum required metadata format:

```text
sample-id  species
```

---

## 🧬 Scientific Basis

This pipeline is based on:

Abbasi, A. M., Nasir, S.  
*A comparative study of the microbiomes of the ticks *Rhipicephalus microplus* and *Hyalomma anatolicum***

All analyses follow standard microbiome workflows using QIIME2.

---

## 📜 License

This project is licensed under the MIT License.  
You are free to use, modify, and distribute this pipeline, provided that proper attribution is given to the original author.

---

## 👨‍💻 Authors

- Filipa Sousa  
- Melissa Leal  
- Rafael Machado  
- Rúben Pesca
```