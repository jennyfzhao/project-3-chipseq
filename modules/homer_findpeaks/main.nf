#!/usr/bin/env nextflow

nextflow.enable.types = true

process FINDPEAKS {
    tag replicate
    label 'process_single'
    container 'docker://ghcr.io/bu-cds-bf528/homer_samtools:latest'

    input:
    record(replicate: String, ip_tags: Path, input_tags: Path)

    output:
    record(
        replicate: replicate,
        peaks: file("${replicate}_peaks.txt")
    )

    script:
    """
    findPeaks "${ip_tags}" -style factor -i "${input_tags}" \
        -o "${replicate}_peaks.txt"
    """

    stub:
    """
    touch "${replicate}_peaks.txt"
    """
}
