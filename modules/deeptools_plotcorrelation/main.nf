#!/usr/bin/env nextflow

nextflow.enable.types = true

process PLOTCORRELATION {
    label 'process_single'
    container 'docker://ghcr.io/bu-cds-bf528/deeptools:latest'

    input:
    summary_matrix: Path

    output:
    record(
        heatmap: file('correlation_plot.png'),
        matrix: file('correlation_matrix.tsv')
    )

    script:
    """
    plotCorrelation --corData "${summary_matrix}" \
        --corMethod spearman \
        --whatToPlot heatmap \
        --skipZeros \
        --plotNumbers \
        --plotFile correlation_plot.png \
        --outFileCorMatrix correlation_matrix.tsv
    """

    stub:
    """
    touch correlation_plot.png correlation_matrix.tsv
    """
}
