function plot_style(ax, plotType)
% 在绘图结束后设置指定图形类型的网格与线宽
% ax为坐标轴句柄，plotType为psd、asd、time或bode
% 不改变数据、坐标尺度、单位或图窗尺寸

switch lower(char(plotType))
    case {'psd', 'asd', 'bode'}
        minor = 'on';
    case 'time'
        minor = 'off';
    otherwise
        error('图形类型必须为psd、asd、time或bode。');
end

for i = 1:numel(ax)
    set(ax(i), 'XGrid', 'on', 'YGrid', 'on', ...
        'XMinorGrid', minor, 'YMinorGrid', minor, ...
        'GridLineStyle', '-', 'MinorGridLineStyle', ':', ...
        'GridAlpha', 0.15, 'MinorGridAlpha', 0.10, ...
        'Layer', 'bottom', 'Color', 'w');
    set(findobj(ax(i), 'Type', 'line'), 'LineWidth', 1);
    ax(i).Title.String = '';
end
end
