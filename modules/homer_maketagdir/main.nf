#!/usr/bin/env nextflow

nextflow.enable.types = true

process TAGDIR {
    tag sample_id
    label 'process_single'
    container 'docker://ghcr.io/bu-cds-bf528/homer_samtools:latest'

    input:
    record(sample_id: String, bam: Path)

    output:
    record(
        sample_id: sample_id,
        tag_dir: file("${sample_id}_tags")
    )

    script:
    """
    makeTagDirectory "${sample_id}_tags" "${bam}"
    """

    stub:
    """
    mkdir "${sample_id}_tags"
    """
}
