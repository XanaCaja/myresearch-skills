function fig = figure_standard(mode, figName)
% 统一科研绘图格式
% mode = 0：普通分析图
% mode = 1：论文单图-长方形
% mode = 2：论文双图-正方形（默认，每张独立图窗）
% mode = 3：PPT单图
% mode = 4：PPT双图
% mode = 5：论文单图-正方形（实际绘图区宽高相等）
% mode = 6：论文双图-长方形（备选，每张独立图窗）
%
% 本函数只创建并显示图窗，不自动保存图片或写入文件。

if nargin < 1
    mode = 0;
end

if nargin < 2 || isempty(figName)
    figName = '科研绘图';
end

switch mode
    case 0
        W = 12;
        H = 7.5;
        FS = 12;
        LS = 12;
        LW = 1.5;
        AW = 0.75;

    case 1
        W = 12;
        H = 7.5;
        FS = 12;
        LS = 12;
        LW = 1.5;
        AW = 0.75;

    case 2
        W = 7.5;
        H = 7;
        FS = 12;
        LS = 12;
        LW = 1.2;
        AW = 0.75;

    case 3
        W = 22;
        H = 12;
        FS = 18;
        LS = 18;
        LW = 2;
        AW = 1;

    case 4
        W = 14.5;
        H = 10;
        FS = 18;
        LS = 16;
        LW = 2;
        AW = 1;

    case 5
        W = 12;
        H = 11.5;
        FS = 12;
        LS = 12;
        LW = 1.5;
        AW = 0.75;

    case 6
        W = 7.5;
        H = 5.5;
        FS = 12;
        LS = 12;
        LW = 1.2;
        AW = 0.75;

    otherwise
        error('绘图模式必须为0至6。');
end

% 创建白色背景图窗，尺寸单位为厘米
fig = figure('Units', 'centimeters', ...
    'Position', [5, 5, W, H], ...
    'Color', 'w', 'Name', figName, 'NumberTitle', 'off');

% 论文单坐标系图的初始位置与形状标记，供最终紧凑布局读取
pos = [0.12, 0.13, 0.84, 0.82];
if mode == 1
    pos = [0.16, 0.16, 0.80, 0.78];
    setappdata(fig, 'PaperAxesShape', 'rectangle');
elseif mode == 2
    pos = [0.22, 0.17, 0.72, 5.4/7];
    setappdata(fig, 'PaperAxesShape', 'square');
elseif mode == 6
    pos = [0.22, 0.22, 0.72, 0.70];
    setappdata(fig, 'PaperAxesShape', 'rectangle');
elseif mode == 5
    pos = [0.16, 0.12, 0.80, 9.6/11.5];
    setappdata(fig, 'PaperAxesShape', 'square');
end

% 设置坐标轴默认格式
set(fig, ...
    'DefaultAxesColor', 'w', ...
    'DefaultAxesPosition', pos, ...
    'DefaultAxesLabelFontSizeMultiplier', 1, ...
    'DefaultAxesXMinorGrid', 'off', ...
    'DefaultAxesYMinorGrid', 'off', ...
    'DefaultAxesFontName', 'Times New Roman', ...
    'DefaultAxesFontSize', FS, ...
    'DefaultAxesFontWeight', 'normal', ...
    'DefaultAxesLineWidth', AW, ...
    'DefaultAxesTickDir', 'in', ...
    'DefaultAxesBox', 'on', ...
    'DefaultAxesXGrid', 'off', ...
    'DefaultAxesYGrid', 'off', ...
    'DefaultAxesColorOrder', [ ...
        0, 114, 189; ...
        217, 83, 25; ...
        237, 177, 32; ...
        126, 47, 142; ...
        119, 172, 48; ...
        0, 0, 0] / 255);

if mode == 5 || mode == 2
    set(fig, 'DefaultAxesPlotBoxAspectRatio', [1, 1, 1]);
end

% 设置曲线默认线宽
set(fig, 'DefaultLineLineWidth', LW);

% 设置文字和图例默认格式
set(fig, ...
    'DefaultTextFontName', 'SimSun', ...
    'DefaultTextFontSize', FS, ...
    'DefaultColorbarFontSize', FS, ...
    'DefaultLegendFontName', 'Times New Roman', ...
    'DefaultLegendFontSize', LS, ...
    'DefaultLegendBox', 'off');

end
