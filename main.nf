#!/usr/bin/env nextflow

nextflow.enable.types = true

// Include your modules here
include { FASTQC } from './modules/fastqc/main'
include { TRIM } from './modules/trimmomatic/main'
include { BOWTIE2_BUILD } from './modules/bowtie2_build/main'
include { BOWTIE2_ALIGN } from './modules/bowtie2_align/main'
include { SAMTOOLS_SORT } from './modules/samtools_sort/main'
include { SAMTOOLS_IDX } from './modules/samtools_idx/main'
include { SAMTOOLS_FLAGSTAT } from './modules/samtools_flagstat/main'
include { MULTIQC } from './modules/multiqc/main'
include { BAMCOVERAGE } from './modules/deeptools_bamcoverage/main'
include { MULTIBWSUMMARY } from './modules/deeptools_multibwsummary/main'
include { PLOTCORRELATION } from './modules/deeptools_plotcorrelation/main'
include { PLOTFINGERPRINT } from './modules/deeptools_plotfingerprint/main'

params {
    subsampled_samplesheet: String
    adapter_fa: String
    genome: String
}

workflow {
    samples = channel
        .fromPath(params.subsampled_samplesheet, checkIfExists: true)
        .splitCsv(header: true)
        .map { row ->
            record(
                sample_id: row.name as String,
                fastq: file(row.path as String, checkIfExists: true)
            )
        }

    fastqc_results = FASTQC(samples)
    fastqc_results.view { result ->
        "${result.sample_id}: ${result.html}, ${result.zip}"
    }

    adapter = file(params.adapter_fa, checkIfExists: true)

    trimmed = TRIM(samples, adapter)
    genome = file(params.genome, checkIfExists: true)
    index = BOWTIE2_BUILD(genome)
    aligned = BOWTIE2_ALIGN(trimmed, index)
    sorted = SAMTOOLS_SORT(aligned)

    bam_indexes = SAMTOOLS_IDX(sorted)

    indexed_bams = sorted.join(bam_indexes, by: 'sample_id')

    PLOTFINGERPRINT(indexed_bams.toList()).view { plot ->
        "Fingerprint plot: ${plot}"
    }

    coverage_tracks = BAMCOVERAGE(indexed_bams)

    coverage_tracks.view { result ->
        "${result.sample_id}: ${result.bigwig}"
    }

    bigwig_files = coverage_tracks.map { result -> result.bigwig }.toList()
    coverage_matrix = MULTIBWSUMMARY(bigwig_files)

    PLOTCORRELATION(coverage_matrix).view { result ->
        "Correlation heatmap: ${result.heatmap}\nCorrelation matrix: ${result.matrix}"
    }

    alignment_stats = SAMTOOLS_FLAGSTAT(sorted)

    qc_files = fastqc_results.map { result -> result.zip }
        .mix(trimmed.map { result -> result.log })
        .mix(alignment_stats.map { result -> result.flagstat })
        .toList()

    MULTIQC(qc_files).view { report -> "MultiQC report: ${report}" }

    bam_indexes.view { result -> "${result.sample_id}: ${result.bai}" }
    alignment_stats.view { result -> "${result.sample_id}: ${result.flagstat}" }

    aligned.view { result -> "${result.sample_id}: ${result.log}" }
    sorted.view { result -> "${result.sample_id}: ${result.bam}" }
}