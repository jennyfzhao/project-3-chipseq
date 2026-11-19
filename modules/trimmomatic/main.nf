#!/usr/bin/env nextflow

nextflow.enable.types = true

process TRIM {
    tag sample_id
    label 'process_single'
    container 'docker://ghcr.io/bu-cds-bf528/trimmomatic:latest'

    input:
    record(sample_id: String, fastq: Path)
    adapter_fa: Path

    output:
    record(
        sample_id: sample_id,
        fastq: file("${sample_id}_trimmed.fastq.gz"),
        log: file("${sample_id}_trim.log")
    )

    script:
    """
    trimmomatic SE -threads ${task.cpus} -phred33 \
        "${fastq}" "${sample_id}_trimmed.fastq.gz" \
        "ILLUMINACLIP:${adapter_fa}:2:30:10" \
        SLIDINGWINDOW:4:15 MINLEN:36 \
        > "${sample_id}_trim.log" 2>&1
    """

    stub:
    """
    touch "${sample_id}_trimmed.fastq.gz" "${sample_id}_trim.log"
    """
}
