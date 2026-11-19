#!/usr/bin/env nextflow

nextflow.enable.types = true

process MULTIQC {
    label 'process_single'
    container 'docker://ghcr.io/bu-cds-bf528/multiqc:latest'

    input:
    qc_files: List<Path>

    output:
    file('multiqc_report.html')

    script:
    """
    multiqc --require-logs -m fastqc -m trimmomatic -m samtools .
    """

    stub:
    """
    touch multiqc_report.html
    """
}
