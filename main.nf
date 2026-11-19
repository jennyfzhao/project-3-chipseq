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
include { TAGDIR } from './modules/homer_maketagdir/main'
include { FINDPEAKS } from './modules/homer_findpeaks/main'
include { POS2BED } from './modules/homer_pos2bed/main'
include { BEDTOOLS_INTERSECT } from './modules/bedtools_intersect/main'
include { BEDTOOLS_REMOVE } from './modules/bedtools_remove/main'
include { ANNOTATE } from './modules/homer_annotatepeaks/main'
include { COMPUTEMATRIX } from './modules/deeptools_computematrix/main'
include { PLOTPROFILE } from './modules/deeptools_plotprofile/main'
include { FIND_MOTIFS_GENOME } from './modules/homer_findmotifsgenome/main'

params {
    samplesheet: String
    adapter_fa: String
    genome: String
    gtf: String
    blacklist: String
    ucsc_genes: String
}

workflow {
    main:
    samples = channel
        .fromPath(params.samplesheet, checkIfExists: true)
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

    tag_dirs = TAGDIR(sorted)

    ip_tag_dirs = tag_dirs
        .filter { sample -> sample.sample_id.startsWith('IP_') }
        .map { sample ->
            record(
                replicate: sample.sample_id.replaceFirst('^IP_', '').replaceFirst('_subset$', ''),
                ip_tags: sample.tag_dir
            )
        }

    input_tag_dirs = tag_dirs
        .filter { sample -> sample.sample_id.startsWith('INPUT_') }
        .map { sample ->
            record(
                replicate: sample.sample_id.replaceFirst('^INPUT_', '').replaceFirst('_subset$', ''),
                input_tags: sample.tag_dir
            )
        }

    peak_pairs = ip_tag_dirs.join(input_tag_dirs, by: 'replicate')
    peak_calls = FINDPEAKS(peak_pairs)

    peak_beds = POS2BED(peak_calls)

    rep1_peaks = peak_beds
        .filter { result -> result.replicate == 'rep1' }
        .map { result -> record(pair_key: 'replicates', rep1_bed: result.bed) }

    rep2_peaks = peak_beds
        .filter { result -> result.replicate == 'rep2' }
        .map { result -> record(pair_key: 'replicates', rep2_bed: result.bed) }

    replicate_beds = rep1_peaks.join(rep2_peaks, by: 'pair_key')
    reproducible_peaks = BEDTOOLS_INTERSECT(replicate_beds)

    blacklist = file(params.blacklist, checkIfExists: true)
    filtered_peaks = BEDTOOLS_REMOVE(reproducible_peaks, blacklist)

    motif_results = FIND_MOTIFS_GENOME(filtered_peaks, genome)

    motif_results.view { directory ->
        "Motif enrichment results: ${directory}"
    }

    gtf = file(params.gtf, checkIfExists: true)
    annotated_peaks = ANNOTATE(filtered_peaks, genome, gtf)

    annotated_peaks.view { result -> "Annotated peaks: ${result}" }

    filtered_peaks.view { bed -> "Blacklist-filtered peaks: ${bed}" }

    reproducible_peaks.view { bed -> "Reproducible peaks: ${bed}" }

    peak_beds.view { result ->
        "${result.replicate}: ${result.bed}"
    }

    peak_calls.view { result -> "${result.replicate}: ${result.peaks}" }

    tag_dirs.view { result ->
        "${result.sample_id}: ${result.tag_dir}"
    }

    bam_indexes = SAMTOOLS_IDX(sorted)

    indexed_bams = sorted.join(bam_indexes, by: 'sample_id')

    fingerprint_plot = PLOTFINGERPRINT(indexed_bams.toList())
    fingerprint_plot.view { plot -> "Fingerprint plot: ${plot}" }

    coverage_tracks = BAMCOVERAGE(indexed_bams)

    genes = file(params.ucsc_genes, checkIfExists: true)
    ip_tracks = coverage_tracks.filter { sample -> sample.sample_id.startsWith('IP_') }

    gene_matrices = COMPUTEMATRIX(ip_tracks, genes)
    gene_profiles = PLOTPROFILE(gene_matrices)

    gene_profiles.view { result ->
        "Gene-body profile for ${result.sample_id}: ${result.plot}"
    }

    coverage_tracks.view { result ->
        "${result.sample_id}: ${result.bigwig}"
    }

    bigwig_files = coverage_tracks.map { result -> result.bigwig }.toList()
    coverage_matrix = MULTIBWSUMMARY(bigwig_files)

    correlation_results = PLOTCORRELATION(coverage_matrix)
    correlation_results.view { result ->
        "Correlation heatmap: ${result.heatmap}\nCorrelation matrix: ${result.matrix}"
    }

    alignment_stats = SAMTOOLS_FLAGSTAT(sorted)

    qc_files = fastqc_results.map { result -> result.zip }
        .mix(trimmed.map { result -> result.log })
        .mix(alignment_stats.map { result -> result.flagstat })
        .toList()

    multiqc_report = MULTIQC(qc_files)
    multiqc_report.view { report -> "MultiQC report: ${report}" }

    bam_indexes.view { result -> "${result.sample_id}: ${result.bai}" }
    alignment_stats.view { result -> "${result.sample_id}: ${result.flagstat}" }

    aligned.view { result -> "${result.sample_id}: ${result.log}" }
    sorted.view { result -> "${result.sample_id}: ${result.bam}" }

    publish:
    multiqc = multiqc_report
    correlation = correlation_results
    fingerprint = fingerprint_plot
    bigwigs = coverage_tracks.map { result -> result.bigwig }
    filtered = filtered_peaks
    annotations = annotated_peaks
    profiles = gene_profiles.map { result -> result.plot }
    motifs = motif_results
    replicate_peaks = peak_calls.map { result -> result.peaks }
}

output {
    multiqc {
        path 'qc'
        mode 'copy'
    }
    correlation {
        path 'qc'
        mode 'copy'
    }
    fingerprint {
        path 'qc'
        mode 'copy'
    }
    bigwigs {
        path 'bigwig'
        mode 'copy'
    }
    filtered {
        path 'peaks'
        mode 'copy'
    }
    annotations {
        path 'peaks'
        mode 'copy'
    }
    profiles {
        path 'profiles'
        mode 'copy'
    }
    motifs {
        path '.'
        mode 'copy'
    }
    replicate_peaks {
        path 'peaks'
        mode 'copy'
    }
}