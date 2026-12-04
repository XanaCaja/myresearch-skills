function plot_style(ax, plotType, useMinor)
% 绘图完成后设置曲线线宽及主次网格开关
% 网格外观采用MATLAB默认值
% FFT和相干函数可通过第三个参数开启次网格

if nargin < 3
    useMinor = false;
end

switch lower(char(plotType))
    case {'psd', 'asd', 'bode'}
        minor = 'on';
    case {'time', 'identification', 'residual', 'step'}
        minor = 'off';
    case {'fft', 'coherence'}
        if useMinor
            minor = 'on';
        else
            minor = 'off';
        end
    otherwise
        error('不支持的图形类型。');
end

for i = 1:numel(ax)
    set(ax(i), 'XGrid', 'on', 'YGrid', 'on', ...
        'XMinorGrid', minor, 'YMinorGrid', minor);
    set(findobj(ax(i), 'Type', 'line'), 'LineWidth', 1);
end
end
