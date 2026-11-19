#!/usr/bin/env nextflow

nextflow.enable.types = true

process SAMTOOLS_IDX {
    tag sample_id
    label 'process_single'
    container 'docker://ghcr.io/bu-cds-bf528/samtools:latest'

    input:
    record(sample_id: String, bam: Path)

    output:
    record(
        sample_id: sample_id,
        bai: file("${sample_id}.sorted.bam.bai")
    )

    script:
    """
    samtools index -b "${bam}" "${sample_id}.sorted.bam.bai"
    """

    stub:
    """
    touch "${sample_id}.sorted.bam.bai"
    """
}
