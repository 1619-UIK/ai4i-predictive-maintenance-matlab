clear; clc; close all;

% 1. Veriyi dosyadan çek ve mühendislik özelliklerini hesapla
T = readtable('ai4i2020.csv');
vars = T.Properties.VariableNames;

rpmCol = vars{contains(vars, 'Rotational', 'IgnoreCase', true)};
trqCol = vars{contains(vars, 'Torque', 'IgnoreCase', true)};
airCol = vars{contains(vars, 'AirTemperature', 'IgnoreCase', true)};
prcCol = vars{contains(vars, 'ProcessTemperature', 'IgnoreCase', true)};

[T.Power_W, T.DeltaT_K] = muhendislikOzellikleri( ...
    T.(rpmCol), T.(trqCol), T.(airCol), T.(prcCol));

% 2. Arıza tiplerini döngüyle topla
ariizaKodlari = {'HDF', 'PWF', 'OSF', 'TWF'};
nTip = length(ariizaKodlari);

ortGucDizi    = nan(1, nTip);
ortDeltaTDizi = nan(1, nTip);
adetDizi      = zeros(1, nTip);

for i = 1:nTip
    kod = ariizaKodlari{i};
    idxSutun = contains(vars, kod, 'IgnoreCase', true);
    if any(idxSutun)
        maske = (T.(vars{idxSutun}) == 1);
        adetDizi(i) = sum(maske);
        if adetDizi(i) > 0
            ortGucDizi(i)    = mean(T.Power_W(maske));
            ortDeltaTDizi(i) = mean(T.DeltaT_K(maske));
        end
    end
end

% 3. Subplot ile çizgi grafiği 
xIdx = 1:nTip;
genelGucOrt    = mean(T.Power_W);
genelDeltaTOrt = mean(T.DeltaT_K);

figure('Name', 'Arıza Tipleri Fiziksel Rejim Karşılaştırması', 'Color', 'w');

% Sol panel: Ortalama mekanik güç [W]
subplot(1, 2, 1);
plot(xIdx, ortGucDizi, '-o', 'Color', [0.00 0.45 0.74], ...
    'LineWidth', 2, 'MarkerSize', 8, 'MarkerFaceColor', [0.00 0.45 0.74]);
hold on;
yline(genelGucOrt, '--', 'Genel Ort.', 'Color', [0.85 0.33 0.10], ...
    'LineWidth', 1.6, 'LabelHorizontalAlignment', 'left');
hold off;
set(gca, 'XTick', xIdx, 'XTickLabel', ariizaKodlari, ...
    'XColor', 'k', 'YColor', 'k', 'Box', 'on');
xlim([0.6, nTip + 0.4]);
ylabel('Ortalama Güç [W]', 'Color', 'k');
title('Arıza Tipine Göre Mil Gücü', 'Color', 'k');
grid on;

% Sağ panel: Ortalama sıcaklık farkı [K]
subplot(1, 2, 2);
plot(xIdx, ortDeltaTDizi, '-s', 'Color', [0.13 0.55 0.13], ...
    'LineWidth', 2, 'MarkerSize', 8, 'MarkerFaceColor', [0.13 0.55 0.13]);
hold on;
yline(genelDeltaTOrt, '--', 'Genel Ort.', 'Color', [0.85 0.33 0.10], ...
    'LineWidth', 1.6, 'LabelHorizontalAlignment', 'left');
hold off;
set(gca, 'XTick', xIdx, 'XTickLabel', ariizaKodlari, ...
    'XColor', 'k', 'YColor', 'k', 'Box', 'on');
xlim([0.6, nTip + 0.4]);
ylabel('Ortalama \Delta T [K]', 'Color', 'k');
title('Arıza Tipine Göre T_{proses} - T_{hava}', 'Color', 'k');
grid on;

sgtitle('AI4I 2020 - Fiziksel Özelliklerin Arıza Tipleriyle Karşılaştırılması', 'Color', 'k');

% =========================================================================
% YEREL FONKSİYON
% =========================================================================
function [guc_W, deltaT_K] = muhendislikOzellikleri(devir_rpm, tork_Nm, t_hava, t_proses)
% Açısal hız [rad/s] ve mekanik şaft gücü [W]
omega = 2 * pi * devir_rpm / 60;
guc_W = tork_Nm .* omega;

% Proses ile ortam arasındaki sıcaklık farkı [K]
deltaT_K = t_proses - t_hava;
end