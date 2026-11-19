#!/usr/bin/env nextflow

nextflow.enable.types = true

process BAMCOVERAGE {
    tag sample_id
    label 'process_low'
    container 'docker://ghcr.io/bu-cds-bf528/deeptools:latest'

    input:
    record(sample_id: String, bam: Path, bai: Path)

    output:
    record(
        sample_id: sample_id,
        bigwig: file("${sample_id}.bw")
    )

    script:
    """
    bamCoverage --bam "${bam}" \
        --outFileName "${sample_id}.bw" \
        --binSize 50 \
        --numberOfProcessors ${task.cpus}
    """

    stub:
    """
    touch "${sample_id}.bw"
    """
}
