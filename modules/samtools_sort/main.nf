#!/usr/bin/env nextflow

nextflow.enable.types = true

process SAMTOOLS_SORT {
    tag sample_id
    label 'process_single'
    container 'docker://ghcr.io/bu-cds-bf528/samtools:latest'

    input:
    record(sample_id: String, sam: Path)

    output:
    record(
        sample_id: sample_id,
        bam: file("${sample_id}.sorted.bam")
    )

    script:
    """
    samtools sort -o "${sample_id}.sorted.bam" "${sam}"
    """

    stub:
    """
    touch "${sample_id}.sorted.bam"
    """
}
