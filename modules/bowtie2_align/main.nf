#!/usr/bin/env nextflow

nextflow.enable.types = true

process BOWTIE2_ALIGN {
    tag sample_id
    label 'process_low'
    container 'docker://ghcr.io/bu-cds-bf528/bowtie2:latest'

    input:
    record(sample_id: String, fastq: Path)
    index: Path

    output:
    record(
        sample_id: sample_id,
        sam: file("${sample_id}.sam"),
        log: file("${sample_id}_bowtie2.log")
    )

    script:
    """
    bowtie2 -p ${task.cpus} -x "${index}/grch38" \
        -U "${fastq}" -S "${sample_id}.sam" \
        2> "${sample_id}_bowtie2.log"
    """

    stub:
    """
    touch "${sample_id}.sam" "${sample_id}_bowtie2.log"
    """
}
