%% ============================================================
%  DOT PLOTS (STRICT COLUMNS PER FLY FILE)
%  Each dot   = 1 ROI/cell (NO x-jitter, straight column)
%  Each big ● = 1 fly mean (biological replicate; 1 source series)
%  Group bar  = mean across flys ± 95% CI
%
%  Panel: RAW
%  Saves one PNG for meanDffPost
%% ============================================================

baseDir = fileparts(mfilename('fullpath'));

%% ===================== USER INPUT =====================

% --------- Put fly EXCEL FILES INSIDE EACH GROUP ----------
groups(1).label = 'SS59882(pC2la)';
groups(1).files = {
    'TSeries-05082024-1742-442_metrics_cells.xlsx'
    'TSeries-05082024-1742-464_metrics_cells.xlsx'
    'TSeries-05082024-1742-456_metrics_cells.xlsx'
    'TSeries-05082024-1742-461_metrics_cells.xlsx'
    'TSeries-05082024-1742-473_metrics_cells.xlsx'
    'TSeries-05082024-1742-468_metrics_cells.xlsx'
};

groups(2).label = 'SS59848(pC2l,b&c)';
groups(2).files = {
    'TSeries-05082024-1742-495_metrics_cells.xlsx'
    'TSeries-05082024-1742-496_metrics_cells.xlsx'
    'TSeries-05082024-1742-512_metrics_cells.xlsx'
    'TSeries-05082024-1742-507_metrics_cells.xlsx'
    'TSeries-05082024-1742-551_metrics_cells.xlsx'
    'TSeries-05082024-1742-533_metrics_cells.xlsx'
    'TSeries-05082024-1742-539_metrics_cells.xlsx'
};

groups(3).label = 'SS59853(pC2l,d&b)';
groups(3).files = {
    'TSeries-05082024-1742-608_metrics_cells.xlsx'
    'TSeries-05082024-1742-607_metrics_cells.xlsx'
    'TSeries-05082024-1742-610_metrics_cells.xlsx'
    'TSeries-05082024-1742-615_metrics_cells.xlsx'
    'TSeries-05082024-1742-655_metrics_cells.xlsx'
    'TSeries-05082024-1742-650_metrics_cells.xlsx'
};

groups(4).label = 'PIP5';
groups(4).files = {
   'TSeries-05082024-1742-736_metrics_cells.xlsx'
    'TSeries-05082024-1742-757_metrics_cells.xlsx'
    'TSeries-05082024-1742-753_metrics_cells.xlsx'
    'TSeries-05082024-1742-750_metrics_cells.xlsx'
    'TSeries-05082024-1742-746_metrics_cells.xlsx'
    'TSeries-05082024-1742-747_metrics_cells.xlsx'
    'TSeries-05082024-1742-748_metrics_cells.xlsx'
};

mergedWorkbook = fullfile(baseDir,'Excel','merged_metrics_cells.xlsx');
assert(exist(mergedWorkbook,'file')==2, 'Missing merged workbook:\n%s', mergedWorkbook);

outFolder = fullfile(baseDir,'Plots');
if ~isfolder(outFolder), mkdir(outFolder); end
if exist(outFolder,'dir')~=7, outFolder = pwd; end

%% ---- Conditions (primary + fallback) ----
conds = { ...
    struct('name','RAW',    'primary','cells_raw',    'fallback','cells') ...
    };

%% Metrics (must match Excel column names)
metrics = {'meanDffPost', 'Mean \DeltaF/F (post window)'};

%% ===================== STYLE =====================
% Clear separation between GROUPS on x-axis
groupGap = 7.5;                 % bigger = more separation
showCI   = true;
showGroupMeanLine = true;

% Points
cellDotSize = 14;               % cells are many; smaller looks cleaner
cellAlpha   = 0.25;

flyDotSize  = 50;              % fly mean bold
flyAlpha    = 1.0;

% *** CRITICAL: strict vertical columns ***
cellJitterWidth = 0.0;          % <-- MUST be 0 for perfectly straight columns

% Spacing between fly columns within each group
flyColSpacing = 1.0;           % increase if columns still feel cramped

% Draw faint vertical guide lines for each fly column
drawFlyGuides = false;

% Colors (one per group)
cols = zeros(numel(groups),3);

%% ===================== VALIDATION =====================
nG = numel(groups);
assert(nG >= 1, 'No groups provided.');

for g = 1:nG
    assert(isfield(groups(g),'label') && isfield(groups(g),'files'), ...
        'Each group must have fields: label and files');
    assert(iscell(groups(g).files) && ~isempty(groups(g).files), ...
        'Group %d (%s) has no files.', g, groups(g).label);
end

groupCenters = (1:nG) * groupGap;

%% ============================================================
%  Load all fly tables once: T{g,a,c}
%% ============================================================
T = cell(nG, 80, numel(conds));
usedSheet = cell(nG, 80, numel(conds));
nFlys = zeros(nG,1);

mergedTables = cell(1,numel(conds));
for c = 1:numel(conds)
    [mergedTables{c}, usedSheetMerged] = tryReadSheet(mergedWorkbook, conds{c}.primary, conds{c}.fallback);
    if isempty(mergedTables{c})
        error('Could not read sheet "%s" from merged workbook:\n%s', conds{c}.primary, mergedWorkbook);
    end
    if ~any(strcmp(mergedTables{c}.Properties.VariableNames,'SourceFile'))
        error('Merged workbook sheet "%s" is missing column "SourceFile".', usedSheetMerged);
    end
end

for g = 1:nG
    nFlys(g) = numel(groups(g).files);
    fprintf('\n===== GROUP: %s (flys=%d) =====\n', groups(g).label, nFlys(g));

    for a = 1:nFlys(g)
        sourceFile = groups(g).files{a};

        for c = 1:numel(conds)
            TabAll = mergedTables{c};
            keep = strcmp(string(TabAll.SourceFile), sourceFile);
            Tab = TabAll(keep,:);
            if isempty(Tab)
                error('No rows found for source file "%s" in sheet "%s".', sourceFile, conds{c}.primary);
            end
            [~, sh] = tryReadSheet(mergedWorkbook, conds{c}.primary, conds{c}.fallback);
            T{g,a,c} = Tab;
            usedSheet{g,a,c} = sh;
        end
    end
end

%% ============================================================
%  Validate required columns
%% ============================================================
reqCols = [{'ROI'}, metrics(:,1)'];

for g = 1:nG
    for a = 1:nFlys(g)
        for c = 1:numel(conds)
            if isempty(T{g,a,c}), continue; end
            vn = T{g,a,c}.Properties.VariableNames;
            for r = 1:numel(reqCols)
                if ~any(strcmp(vn, reqCols{r}))
                    error('Missing column "%s" in group=%s fly=%d sheet="%s"\nFile:\n%s', ...
                        reqCols{r}, groups(g).label, a, usedSheet{g,a,c}, groups(g).files{a});
                end
            end
        end
    end
end

%% ============================================================
%  Plot per metric
%% ============================================================
for mi = 1:size(metrics,1)
    key  = metrics{mi,1};
    ylab = metrics{mi,2};

    % shared y limits
    allY = [];
    for g = 1:nG
        for a = 1:nFlys(g)
            for c = 1:numel(conds)
                if isempty(T{g,a,c}), continue; end
                y = T{g,a,c}.(key);
                y = y(isfinite(y));
                allY = [allY; y(:)];
            end
        end
    end

    if isempty(allY)
        warning('Metric "%s" has no finite values anywhere. Skipping.', key);
        continue;
    end

    yMin = min(allY); yMax = max(allY);
    if yMin == yMax, yMin = yMin - 1; yMax = yMax + 1; end
    pad = 0.06*(yMax-yMin);
    yLimUse = [yMin-pad, yMax+pad];

    hFig = figure('Name', ylab, 'NumberTitle','off'); clf;
    set(hFig,'Color','w');

    for c = 1:numel(conds)
        ax = subplot(1, numel(conds), c); hold(ax,'on');

        % background shading per group
        for g = 1:nG
            xc = groupCenters(g);
            xL = xc - groupGap*0.42;
            xR = xc + groupGap*0.42;
            if mod(g,2)==0
                patch(ax, [xL xR xR xL], [yLimUse(1) yLimUse(1) yLimUse(2) yLimUse(2)], ...
                    [0 0 0], 'FaceAlpha',0.025,'EdgeColor','none');
            end
        end

        for g = 1:nG
            xc = groupCenters(g);
            nA = nFlys(g);
            if nA < 1, continue; end

            % FIXED fly columns (strict)
            flyOffsets = ((1:nA) - mean(1:nA)) * flyColSpacing;

            flyMeans = nan(nA,1);

            for a = 1:nA
                Tab = T{g,a,c};
                if isempty(Tab), continue; end

                y = Tab.(key);
                y = y(isfinite(y));
                if isempty(y), continue; end

                xFly = xc + flyOffsets(a);

                % optional: guide line per fly column
                if drawFlyGuides
                    plot(ax, [xFly xFly], yLimUse, 'Color',[0 0 0 0.05], 'LineWidth', 0.7);
                end

                % CELLS: NO jitter => straight column
                xCells = xFly + (rand(size(y)) - 0.5) * 2 * cellJitterWidth;  % jitterWidth=0 => exact xFly

                scatter(ax, xCells, y, cellDotSize, ...
                    'MarkerFaceColor', cols(g,:), ...
                    'MarkerFaceAlpha', cellAlpha, ...
                    'MarkerEdgeColor', 'none');

                % fly mean (big dot on same column)
                mFly = mean(y,'omitnan');
                flyMeans(a) = mFly;

                scatter(ax, xFly, mFly, 42, ...
    'MarkerFaceColor','none', ...
    'MarkerEdgeColor', cols(g,:), ...
    'LineWidth', 1.8);

            end

            % group mean ±95% CI across fly means
            am = flyMeans(isfinite(flyMeans));
            if ~isempty(am)
                gMean = mean(am);

                if showGroupMeanLine
                    plot(ax, [xc-0.55 xc+0.55], [gMean gMean], 'k-', 'LineWidth', 2.4);
                end

                if showCI && numel(am) >= 2
                    sem = std(am,0) / sqrt(numel(am));
                    ci95 = 1.96 * sem;
                    plot(ax, [xc xc], [gMean-ci95 gMean+ci95], 'k-', 'LineWidth', 1.4);
                    plot(ax, [xc-0.08 xc+0.08], [gMean-ci95 gMean-ci95], 'k-', 'LineWidth', 1.4);
                    plot(ax, [xc-0.08 xc+0.08], [gMean+ci95 gMean+ci95], 'k-', 'LineWidth', 1.4);
                end
            end
        end

        % axes formatting
        xlim(ax, [groupCenters(1)-groupGap*0.8, groupCenters(end)+groupGap*0.8]);
        ylim(ax, yLimUse);
        set(ax, 'XTick', groupCenters, 'XTickLabel', {groups.label});
        xtickangle(ax, 25);
        ylabel(ax, ylab);
        title(ax, conds{c}.name);

        box(ax,'off'); grid(ax,'off');

        % separators between groups
        for gg = 1:(nG-1)
            xSep = (groupCenters(gg) + groupCenters(gg+1))/2;
            plot(ax, [xSep xSep], yLimUse, 'k-', 'LineWidth', 0.8, 'Color',[0 0 0 0.12]);
        end
    end

    sgtitle(ylab, 'FontWeight','bold');

    pngOut = fullfile(outFolder, 'SUPERPLOT_meanDffPost_STRICT_FLYCOLUMNS_RAW.png');
    saveas(hFig, pngOut);
    fprintf('Saved: %s\n\n', pngOut);
end

%% ===================== LOCAL FUNCTIONS =====================

function [Tab, usedSheet] = tryReadSheet(xlsxPath, primary, fallback)
    Tab = [];
    usedSheet = '';

    if ~isempty(primary)
        try
            Tab = readtable(xlsxPath, 'Sheet', primary);
            usedSheet = primary;
            return;
        catch
        end
    end

    if ~isempty(fallback)
        try
            Tab = readtable(xlsxPath, 'Sheet', fallback);
            usedSheet = fallback;
            return;
        catch
        end
    end
end
