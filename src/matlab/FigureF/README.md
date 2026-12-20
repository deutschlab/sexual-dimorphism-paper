# Figure F analysis

`plot_FigureF_local.m` plots the Figure F baseline and song bout distributions
from `Excel/merged_metrics_cells.xlsx`.

Run the script from MATLAB:

```matlab
cd src/matlab/FigureF
plot_FigureF_local
```

The workbook has two sheets:

- `cells_pre`: merged PREONLY baseline tables (`meanDffPre`)
- `cells_smooth`: merged cell tables (`meanDffPost`)

Both sheets include `SourceFile` and `SeriesID` columns used to select rows for
each fly. The script writes `Plots/Panel_F_Excel.fig` and
`Plots/Panel_F_Excel.png` relative to this folder.
