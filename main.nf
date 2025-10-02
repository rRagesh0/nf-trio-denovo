#!/usr/bin/env nextflow

log.info """
         T R I O - W E S - P I P E L I N E
         =================================
         Reference: ${params.reference}
         Reads    : ${params.reads}
         Output   : ${params.outdir}
         """
         .stripIndent()




// ================================= //
// ==      INCLUDE MODULES        == //
// ================================= //

include { FASTQC              } from './modules/fastqc'
include { MULTIQC             } from './modules/multiqc'
include { FASTP               } from './modules/fastp'
include { INDEXING            } from './modules/indexing'
include { BWA_ALIGN           } from './modules/bwa_align'
include { IDXSTATS            } from './modules/idxstats'
include { FLAGSTAT            } from './modules/flagstat'
include { PICARD_DUPLICATES   } from './modules/picard_duplicates'
include { PICARD_QC_METRICS   } from './modules/picard_qc_metrics'
include { KNOWN_SITES_INDEXING} from './modules/known_sites_indexing'
include { BASE_RECALIBRATION  } from './modules/base_recalibration'
include { APPLY_BQSR          } from './modules/apply_bqsr'
include { BAM_INDEXING        } from './modules/bam_indexing'
include { HAPLOTYPE_CALLER    } from './modules/haplotype_caller'
include { COMBINE_GVCFS       } from './modules/combine_gvcfs'
include { GENOTYPE_GVCFS      } from './modules/genotype_gvcfs'
include { SELECT_VARIANTS     } from './modules/select_variants'
include { VARIANT_FILTERING   } from './modules/variant_filtering'
include { MERGE_VARIANTS      } from './modules/merge_variants'
include { FILTER_PASS_VARIANTS} from './modules/filter_pass_variants'
include { DENOVO_VARIANTS     } from './modules/denovo_variants'
include { ANNOVAR_CONVERT     } from './modules/annovar_convert'
include { ANNOVAR_ANNOTATE    } from './modules/annovar_annotate'
include { FINAL_QC            } from './modules/final_qc'
include { VALUABLE_VARIANTS   } from './modules/valuable_variants'




/*
========================================================================================
                         MAIN WORKFLOW
========================================================================================
*/


// --- 1. INPUTS & REFERENCE ---

// Create a channel of single FASTQ files, paired with a sample ID. Used for initial QC.

workflow {

reads_ch_for_fastqc = Channel.fromPath(params.reads)
    .map {
        file -> 
        def sample_id = file.name.replaceAll(/_[12]\.fastq\.gz$/, '')
        return tuple(sample_id,file)

    }

// Group the single FASTQ files back into pairs [sample_id, [read1, read2]]. Used for trimming and alignment.   
reads_ch_paired = reads_ch_for_fastqc.groupTuple()

// Create a channel for the reference genome FASTA file.
reference_ch = Channel.fromPath(params.reference)

// Create channels for the known sites VCFs.
known_sites_snps = file(params.known_sites_snps)

known_sites_indels = file(params.known_sites_indels)



// FASTQC checking the reads

fastqc_ch = FASTQC(reads_ch_for_fastqc)

// Using MULTIQC to analyse the FASTQC results (Is optional can be commented out)

MULTIQC(fastqc_ch.collect())

// Using FASTP to trim adapters and check quality

fastp_output_ch = FASTP(reads_ch_paired)

// Mapping FASTP outputs to make it suitable for BWA-MEM

trimmed_reads_for_bwa = fastp_output_ch.map {
    sample_id, r1, r2, html, json ->

    return tuple(sample_id, [r1,r2])
}

// Creating INDEX and DICT files using PICARD, BWA and SAMTOOLS

indexed_ref_ch = INDEXING(reference_ch)

// Combining output of Indexing with trimmed reads

bwa_input_ch = indexed_ref_ch.combine(trimmed_reads_for_bwa)

// Aligining the trimmed reads with the reference genome using BWA-MEM

bwa_output_ch = BWA_ALIGN(bwa_input_ch)

// Quality checking the aligned BAM file using SAMTOOLS

IDXSTATS(bwa_output_ch)

FLAGSTAT(bwa_output_ch)

// Marking duplicates in the BAM file using PICARD

picard_mark_duplicates_out_ch = PICARD_DUPLICATES(bwa_output_ch)

// Mapping out deduplicated bam with sample ID for gatk

dedup_bam_for_gatk = picard_mark_duplicates_out_ch.map {
    sample_id, dedup_bam, dup_metrics ->

    return tuple(sample_id, dedup_bam)

}

// Combining dedup bam with reference genome files

ch_for_picard_qc = indexed_ref_ch.combine(dedup_bam_for_gatk)

// Run additional Picard QC metrics on the deduplicated BAM files.

PICARD_QC_METRICS(ch_for_picard_qc)

// Indexing known sites VCFs

known_sites_index_out_ch = KNOWN_SITES_INDEXING(known_sites_snps, known_sites_indels)

// Mapping only required index and dict files for gatk

gatk_ref_ch = indexed_ref_ch.map { fasta, fai, dict, amb, ann, bwt, pac, sa ->

    return tuple(fasta, fai, dict)
}

// Generate the BQSR table for each sample.

base_recal_out_ch = BASE_RECALIBRATION(ch_for_picard_qc, known_sites_index_out_ch)

// Channel combining dedup bam and recal table for applying BQSR

bam_recal_join_ch = dedup_bam_for_gatk.join(base_recal_out_ch)

// Combining with reference files

apply_bqsr_in_ch = indexed_ref_ch.combine(bam_recal_join_ch)

// Apply BQSR to create the final, analysis-ready BAM file

apply_bqsr_out_ch = APPLY_BQSR(apply_bqsr_in_ch)

// Index the final recalibrated BAM file before variant calling

indexed_bam_ch = BAM_INDEXING(apply_bqsr_out_ch)

// Prepare input for HaplotypeCaller: combines the GATK reference with the final indexed BAM

haplotype_caller_input_ch = gatk_ref_ch.combine(indexed_bam_ch)

// Call variants per-sample in GVCF mode

haplotype_caller_out_ch = HAPLOTYPE_CALLER(haplotype_caller_input_ch)

// Collect all gVCFs from all samples into a single list

gvcf_list_ch = haplotype_caller_out_ch.collect()

// Combining GVCFs files for genotyping

combined_gvcf_out = COMBINE_GVCFS(gvcf_list_ch, gatk_ref_ch)

// Genotyping the combined GVCF file

genotype_gvcf_out_ch = GENOTYPE_GVCFS(combined_gvcf_out, gatk_ref_ch)

// Seperating out SNPs and INDELS

gatk_select_variant_out = SELECT_VARIANTS(genotype_gvcf_out_ch)

// Filtering each variant files bases on requirements

gatk_variant_filtering_out = VARIANT_FILTERING(gatk_select_variant_out)

// Merging the seperated and filtered variants into single variant file

merge_variants_out = MERGE_VARIANTS(gatk_variant_filtering_out)

// Filtering out variants that doesn't satisfied the filters

filter_pass_variants_out = FILTER_PASS_VARIANTS(merge_variants_out)

// Capturing denovo variants from the total variants

denovo_candidates_vcf_out = DENOVO_VARIANTS(filter_pass_variants_out)

// Converting the vcf file to annovar input file

annovar_convert_out = ANNOVAR_CONVERT(denovo_candidates_vcf_out)

// Annotating the captured denovo variants using annovar

annotated_variants_out = ANNOVAR_ANNOTATE(annovar_convert_out)


// Selecting and viewing meaningful variants from the annotated variants using filters (can be adjusted based on individual requirements) 

prominent_variants_out = VALUABLE_VARIANTS(annotated_variants_out)

def magenta = "\u001B[36m"
def reset   = "\u001B[0m"

Channel.of("TITLE")
    .view { "\n\t\t--- POSSIBLE IMPACTFUL VARIANTS ---\n" }

prominent_variants_out
    .splitText()
    .view { line -> "${magenta}${line}${reset}" }

}

// Performing a final qc using multiqc on all qc files

fastp_reports = fastp_output_ch.map { id, r1, r2, html, json -> [html, json] }.flatMap()
idxstats_files = IDXSTATS.out.map { id, file -> file }
flagstat_files = FLAGSTAT.out.map { id, file -> file }
picard_dup_metrics = picard_mark_duplicates_out_ch.map { id, bam, metrics -> metrics }
picard_qc_metrics = PICARD_QC_METRICS.out.map {id, file1, file2, file3 -> [file1, file2, file3]}.flatMap()

all_qc_files_ch = fastp_reports
    .mix(idxstats_files)
    .mix(flagstat_files)
    .mix(picard_dup_metrics)
    .mix(picard_qc_metrics)

FINAL_QC(all_qc_files_ch.collect())

