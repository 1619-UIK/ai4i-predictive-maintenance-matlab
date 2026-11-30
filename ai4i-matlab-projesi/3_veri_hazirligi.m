T = readtable('ai4i2020.csv');
vars = T.Properties.VariableNames;

rpmCol = vars{contains(vars, 'Rotational', 'IgnoreCase', true)};
trqCol = vars{contains(vars, 'Torque', 'IgnoreCase', true)};
airCol = vars{contains(vars, 'AirTemperature', 'IgnoreCase', true)};
prcCol = vars{contains(vars, 'ProcessTemperature', 'IgnoreCase', true)};

omega = 2 * pi * T.(rpmCol) / 60;
T.Power_W = T.(trqCol) .* omega;
T.DeltaT_K = T.(prcCol) - T.(airCol);