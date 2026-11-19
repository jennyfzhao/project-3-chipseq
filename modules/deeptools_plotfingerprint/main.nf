#!/usr/bin/env nextflow

nextflow.enable.types = true

record IndexedBam {
    sample_id: String
    bam: Path
    bai: Path
}

process PLOTFINGERPRINT {
    label 'process_low'
    container 'docker://ghcr.io/bu-cds-bf528/deeptools:latest'

    input:
    samples: List<IndexedBam>

    output:
    file('fingerprint_plot.png')

    script:
    def bams = samples.collect { sample -> "\"${sample.bam}\"" }.join(' ')
    def labels = samples.collect { sample -> "\"${sample.sample_id}\"" }.join(' ')

    """
    plotFingerprint --bamfiles ${bams} \
        --labels ${labels} \
        --numberOfProcessors ${task.cpus} \
        --plotFile fingerprint_plot.png
    """

    stub:
    """
    touch fingerprint_plot.png
    """
}
