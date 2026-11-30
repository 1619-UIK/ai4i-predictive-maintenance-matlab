clear; clc; close all;

% 1. Verinin dosyadan alınıp listenin oluşturulması
T = readtable('ai4i2020.csv');
vars = T.Properties.VariableNames;

rpmCol = vars{contains(vars, 'Rotational', 'IgnoreCase', true)};
trqCol = vars{contains(vars, 'Torque', 'IgnoreCase', true)};
airCol = vars{contains(vars, 'AirTemperature', 'IgnoreCase', true)};
prcCol = vars{contains(vars, 'ProcessTemperature', 'IgnoreCase', true)};

% 2. Yerel fonksiyonu çağırara özelliklerin türetilmesi
[T.Power_W, T.DeltaT_K] = muhendislikOzellikleri( ...
    T.(rpmCol), T.(trqCol), T.(airCol), T.(prcCol));

% Genel ortalamalar
fprintf('=== GENEL VERI SETI (N = %d) ===\n', height(T));
fprintf('Ortalama Guc: %.1f W | Ortalama DeltaT: %.2f K\n\n', ...
    mean(T.Power_W), mean(T.DeltaT_K));

% 3. Dongu ile ariza tiplerini tek tek incele
ariizaKodlari = {'HDF', 'PWF', 'OSF', 'TWF'};

fprintf('=== ARIZA TİPLERİNE GÖRE ORTALAMALAR ===\n');
for i = 1:length(ariizaKodlari)
    kod = ariizaKodlari{i};

    % Bu arıza kodunu içeren sütunu bul
    idxSutun = contains(vars, kod, 'IgnoreCase', true);

    if any(idxSutun)
        sutunAdi = vars{idxSutun};
        % Arıza = 1 olan satırları seç (mantıksal indeksleme)
        ariizaMaske = (T.(sutunAdi) == 1);
        adet = sum(ariizaMaske);

        if adet > 0
            ortGuc = mean(T.Power_W(ariizaMaske));
            ortDeltaT = mean(T.DeltaT_K(ariizaMaske));
            fprintf('%-4s (Adet: %3d) -> Ort. Guc: %7.1f W | Ort. DeltaT: %5.2f K\n', ...
                kod, adet, ortGuc, ortDeltaT);
        else
            fprintf('%-4s -> Kayit bulunamadi.\n', kod);
        end
    end
end

% =========================================================================
% YEREL FONKSİYONLAR (Her zaman script'in en altında bulunur)
% =========================================================================
function [guc_W, deltaT_K] = muhendislikOzellikleri(devir_rpm, tork_Nm, t_hava, t_proses)
% Açısal hız [rad/s] ve mekanik güç [W]
omega = 2 * pi * devir_rpm / 60;
guc_W = tork_Nm .* omega;

% Proses - ortam sıcaklık farkı [K]
deltaT_K = t_proses - t_hava;
end