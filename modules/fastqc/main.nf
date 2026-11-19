#!/usr/bin/env nextflow

nextflow.enable.types = true

process FASTQC {
    tag sample_id
    label 'process_single'
    container 'docker://ghcr.io/bu-cds-bf528/fastqc:latest'

    input:
    record(sample_id: String, fastq: Path)

    output:
    record(
        sample_id: sample_id,
        html: file("${sample_id}_fastqc.html"),
        zip: file("${sample_id}_fastqc.zip")
    )

    script:
    """
    mkdir fastqc_reports
    fastqc --threads ${task.cpus} --outdir fastqc_reports "${fastq}"
    mv fastqc_reports/*_fastqc.html "${sample_id}_fastqc.html"
    mv fastqc_reports/*_fastqc.zip "${sample_id}_fastqc.zip"
    """

    stub:
    """
    touch "${sample_id}_fastqc.html" "${sample_id}_fastqc.zip"
    """
}
