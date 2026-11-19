#!/usr/bin/env nextflow

nextflow.enable.types = true

process POS2BED {
    tag replicate
    label 'process_single'
    container 'docker://ghcr.io/bu-cds-bf528/homer_samtools:latest'

    input:
    record(replicate: String, peaks: Path)

    output:
    record(
        replicate: replicate,
        bed: file("${replicate}_peaks.bed")
    )

    script:
    """
    pos2bed.pl "${peaks}" > "${replicate}_peaks.bed"
    """

    stub:
    """
    touch "${replicate}_peaks.bed"
    """
}
