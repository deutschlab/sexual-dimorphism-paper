# Figure 7D mean post-window analysis

`plot_Figure7D_local_meanPost.m` plots the RAW `meanDffPost` metric for the
four Figure 7D groups. It reads the combined `Excel/merged_metrics_cells.xlsx`
workbook and selects rows using the source-series filenames in `SourceFile`.

Run the script from MATLAB:

```matlab
cd src/matlab/Figure7D
plot_Figure7D_local_meanPost
```

The script creates `Plots/SUPERPLOT_meanDffPost_STRICT_FLYCOLUMNS_RAW.png`
relative to this folder.

The merged workbook contains the RAW, SMOOTH, and DETREND sheets; the plotting
script is configured to use only `cells_raw`. `SourceFile` records the original
workbook for each row and `FlyID` records the original fly/series identifier.
