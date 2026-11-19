#!/usr/bin/env nextflow

nextflow.enable.types = true

process COMPUTEMATRIX {
    tag sample_id
    label 'process_low'
    container 'docker://ghcr.io/bu-cds-bf528/deeptools:latest'

    input:
    record(sample_id: String, bigwig: Path)
    genes: Path

    output:
    record(
        sample_id: sample_id,
        matrix: file("${sample_id}_matrix.gz")
    )

    script:
    """
    computeMatrix scale-regions \
        -S "${bigwig}" \
        -R "${genes}" \
        -b 2000 -a 2000 \
        -p ${task.cpus} \
        -o "${sample_id}_matrix.gz"
    """

    stub:
    """
    touch "${sample_id}_matrix.gz"
    """
}
