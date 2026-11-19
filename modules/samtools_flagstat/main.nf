#!/usr/bin/env nextflow

nextflow.enable.types = true

process SAMTOOLS_FLAGSTAT {
    tag sample_id
    label 'process_single'
    container 'docker://ghcr.io/bu-cds-bf528/samtools:latest'

    input:
    record(sample_id: String, bam: Path)

    output:
    record(
        sample_id: sample_id,
        flagstat: file("${sample_id}_flagstat.txt")
    )

    script:
    """
    samtools flagstat "${bam}" > "${sample_id}_flagstat.txt"
    """

    stub:
    """
    touch "${sample_id}_flagstat.txt"
    """
}
