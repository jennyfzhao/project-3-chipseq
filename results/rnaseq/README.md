# Published RUNX1-knockdown RNA-seq results

`GSE75070_MCF7_shRUNX1_shNS_RNAseq_log2_foldchange.txt.gz` is the processed expression table used by the notebook for integration with RUNX1 ChIP-seq peaks. It was supplied through the downloaded GSE75070 results and copied without content changes.

The 15,434-row table contains `genename`, `transcript`, `log2FoldChange`, and `padj`. Positive fold changes correspond to higher expression in RUNX1-knockdown cells relative to the non-silencing control. Applying adjusted p < 0.01 and |log2 fold change| > 1 yields 687 upregulated and 466 downregulated records, matching the notebook.

The compressed table is about 384 KiB. The repository retains one copy. Gene-coordinate integration additionally requires the matching GENCODE v45 GTF.

[Source experiment and processed results](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE75070)
