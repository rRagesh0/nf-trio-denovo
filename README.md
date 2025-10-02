# Trio WES De Novo Variant Calling Pipeline

A reproducible Nextflow pipeline for germline variant discovery in parent-child trio data, following GATK Best Practices and including comprehensive quality control.

![Nextflow](https://img.shields.io/badge/nextflow%20-%2323A34E.svg?style=for-the-badge&logo=nextflow&logoColor=white)
![Docker](https://img.shields.io/badge/docker-%230db7ed.svg?style=for-the-badge&logo=docker&logoColor=white)
![Conda](https://img.shields.io/badge/conda-%2344A833.svg?style=for-the-badge&logo=conda&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)

## Introduction

This pipeline automates the analysis of Whole-Exome Sequencing (WES) data from a parent-child trio to identify candidate *de novo* variants. It begins with raw FASTQ files and produces a final, filtered text file of high-impact variants of interest, along with a comprehensive quality control report for the entire run.

## Features
* **GATK Best Practices:** Follows the established workflow for variant discovery.
* **Reproducible & Portable:** Uses Docker containers to ensure the same results anywhere.
* **Comprehensive QC:** Integrates FastQC, Samtools stats, and Picard metrics into a final MultiQC report.
* **Automated Filtering:** Identifies and annotates candidate *de novo* variants.

### Pipeline Diagram
```
![TRIO WES Pipeline](assets/pipeline_workflow.png)

```


## Setup & Installation

Before running the pipeline, please ensure you have the required software installed and databases downloaded.

### Dependencies
1.  **Nextflow** (`>=23.04`): [Install Nextflow](https://www.nextflow.io/docs/latest/getstarted.html#installation)
2.  **An Environment Manager**: Choose one of the two options below.

#### Option 1: Docker (Recommended)
This is the easiest and most reproducible method.
1.  Install **Docker Desktop** on your system: [Install Docker](https://docs.docker.com/get-docker/)
2.  Ensure the Docker Desktop application is running before you launch Nextflow.
3.  Run the pipeline with the `-profile docker` flag.

#### Option 2: Conda / Mamba
If you cannot use Docker, you can create a local Conda environment.
1.  Install [Miniconda or Mamba](https://conda.io/projects/conda/en/latest/user-guide/install/index.html).
2.  Create the environment from the provided `environment.yml` file:
    ```bash
    mamba env create -f environment.yml
    ```
3.  Activate the environment before running Nextflow:
    ```bash
    conda activate trio-wes-env
    ```

### Annovar Setup
Due to its license, `ANNOVAR` must be downloaded and configured manually.
1.  **Download Annovar:** Register and download the `annovar.latest.tar.gz` file from the [Annovar website](https://annovar.openbioinformatics.org/en/latest/user-guide/download/).
2.  **Extract Annovar:**
    ```bash
    tar -zxvf annovar.latest.tar.gz
    ```
3.  **Set the Path:** When you run the pipeline, you must provide the path to this extracted `annovar` directory using the `--annovar_dir` parameter.
4.  **Download Databases:** Run the following commands from within your `annovar` directory to download the required databases. This only needs to be done once.
    ```bash
    # Navigate to your annovar directory
    cd annovar/

    # Download databases
    perl annotate_variation.pl -buildver hg38 -downdb -webfrom annovar refGene humandb/
    perl annotate_variation.pl -buildver hg38 -downdb -webfrom annovar gnomad211_exome humandb/
    perl annotate_variation.pl -buildver hg38 -downdb -webfrom annovar gnomad30_genome humandb/
    perl annotate_variation.pl -buildver hg38 -downdb -webfrom annovar clinvar_20250721 humandb/
    perl annotate_variation.pl -buildver hg38 -downdb -webfrom annovar dbnsfp42a humandb/
    ```

## Pipeline Usage

### Input Data
1.  Place your paired-end FASTQ files in the `data/` directory. Files must be named with a `_1.fastq.gz` and `_2.fastq.gz` suffix (e.g., `sampleA_1.fastq.gz`).
2.  The reference genome and known sites VCFs are large and not included in this repository. The above mentioned files can be downloaded from the provided link
[Reference and Known Sites](https://ddbj.nig.ac.jp/public/public-human-genomes/GRCh38/fasta/)

### Running the Pipeline
The main command to run the pipeline is:
```bash
nextflow run main.nf -profile <docker_or_standard> [options]
```
**Example with Docker:**
```bash
nextflow run main.nf -profile docker --outdir ./trio_results
```
**Example with Conda:**
```bash
# First, activate the environment
conda activate trio-wes-env

# Run the pipeline
nextflow run main.nf -profile standard --outdir ./trio_results
```

### Core Parameters
| Parameter | Description | Default Value |
| :--- | :--- | :--- |
| `--reads` | Path to your input FASTQ files (glob pattern). | `"$baseDir/data/*_{1,2}.fastq.gz"` |
| `--outdir` | The directory where results will be saved. | `"$baseDir/results"` |
| `--annovar_dir`| **Required.** The path to your local Annovar directory. | `null` |
| `--reference` | Path to the reference genome FASTA file. | `"$baseDir/data/resources/GRCh38.genome.fa"`|
| `--known_sites_snps`| Path to the known SNPs VCF file. | `"$baseDir/data/resources/dbsnp_146.hg38.vcf.gz"`|
| `--known_sites_indels`| Path to the known indels VCF file. | `"$baseDir/data/resources/Mills_..._indels.hg38.vcf.gz"`|


## Pipeline Output

The pipeline will create an output directory (default: `results/`) with the following structure:

| Directory | Description |
| :--- | :--- |
| `final_results/` | Contains the final, human-readable report of high-impact variants. |
| `multiqc_final_report/`| A comprehensive QC report for the entire pipeline run. |
| `fastqc/` | FastQC reports of input files. |
| `annotated_variants/`| The full annotated text files from Annovar. |
| `variant_calling/` | All VCF files from GATK and `bcftools`. |
| `base_recal/` | The recalibrated BAM files and their indexes. |
| `dedup/` | Deduplicated BAM files from Picard. |
| `aligned/` | Sorted BAM files from BWA-MEM. |
| `fastp/` | Trimmed FASTQ files and QC reports from `fastp`. |
| `qc/` | Directory containing intermediate QC metrics from Samtools and Picard. |
| `indexes/` | Contains index and dictionary files. |

## Credits
This pipeline was built using [Nextflow](https://www.nextflow.io) and utilizes numerous bioinformatics tools, including but not limited to: FastQC, MultiQC, fastp, BWA, Samtools, Picard, GATK, and ANNOVAR. The containers are provided by the [BioContainers](https://biocontainers.pro/) community.

---

## License

This project is licensed under the MIT License. See the LICENSE file for details.