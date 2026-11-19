#!/usr/bin/env nextflow

nextflow.enable.types = true

process MULTIBWSUMMARY {
    label 'process_low'
    container 'docker://ghcr.io/bu-cds-bf528/deeptools:latest'

    input:
    bigwigs: List<Path>

    output:
    file('bw_all.npz')

    script:
    def tracks = bigwigs.collect { track -> "\"${track}\"" }.join(' ')
    """
    multiBigwigSummary bins \
        --bwfiles ${tracks} \
        --smartLabels \
        --binSize 10000 \
        --numberOfProcessors ${task.cpus} \
        --outFileName bw_all.npz
    """

    stub:
    """
    touch bw_all.npz
    """
}
