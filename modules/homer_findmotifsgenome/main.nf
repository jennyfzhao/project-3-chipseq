#!/usr/bin/env nextflow

nextflow.enable.types = true

process FIND_MOTIFS_GENOME {
    label 'process_low'
    container 'docker://ghcr.io/bu-cds-bf528/homer_samtools:latest'

    input:
    peaks: Path
    genome: Path

    output:
    file('motifs')

    script:
    """
    findMotifsGenome.pl "${peaks}" "${genome}" motifs \
        -size given -p ${task.cpus}
    """

    stub:
    """
    mkdir -p motifs
    touch motifs/knownResults.html motifs/knownResults.txt
    """
}
