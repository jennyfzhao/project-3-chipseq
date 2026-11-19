#!/usr/bin/env nextflow

nextflow.enable.types = true

process PLOTPROFILE {
    tag sample_id
    label 'process_single'
    container 'docker://ghcr.io/bu-cds-bf528/deeptools:latest'

    input:
    record(sample_id: String, matrix: Path)

    output:
    record(
        sample_id: sample_id,
        plot: file("${sample_id}_signal_coverage.png")
    )

    script:
    """
    plotProfile \
        -m "${matrix}" \
        -out "${sample_id}_signal_coverage.png" \
        --plotTitle "${sample_id}" \
        --startLabel TSS \
        --endLabel TES
    """

    stub:
    """
    touch "${sample_id}_signal_coverage.png"
    """
}
