
%% 6.2. Influence of Capacitance on Output Voltage Ripple
% DC/DC Buck Converter
% MATLAB/Simulink R2025b

clc;
close all;

%% 1. Converter parameters

model = 'buck';
load_system(model);

Vin = 24;           % Input voltage [V]
Vout_ref = 12;      % Reference output voltage [V]
fs = 50e3;          % Switching frequency [Hz]
D = 0.5;            % Duty cycle [-]
L = 120e-6;         % Inductance [H]

% Tested capacitance values
C_values = [10 22 47 100] * 1e-6;

% Preallocate arrays
Vout_avg = zeros(size(C_values));
Vout_ripple = zeros(size(C_values));
Vout_max = zeros(size(C_values));
Vout_min = zeros(size(C_values));

%% 2. Theoretical calculations

% Theoretical inductor current ripple
IL_theory = (Vin - Vout_ref)*D/(L*fs);

% Theoretical output voltage ripple
Vout_theory = IL_theory ./ (8*fs*C_values);

%% 3. Run simulations

for k = 1:length(C_values)

    C = C_values(k);

    % Set simulation parameters
    simIn = Simulink.SimulationInput(model);

    simIn = simIn.setVariable('L', L);
    simIn = simIn.setVariable('C', C);

    simIn = simIn.setModelParameter( ...
        'StopTime', '0.02');

    % Run Simulink model
    simOut = sim(simIn);

    % Read output voltage
    data = simOut.get('vout_data');

    t = data.Time;
    Vout = squeeze(data.Data);

    t = t(:);
    Vout = Vout(:);

    % Steady-state interval
    idx = t >= 0.015 & t <= 0.020;

    % Calculate voltage parameters
    Vout_avg(k) = mean(Vout(idx));
    Vout_max(k) = max(Vout(idx));
    Vout_min(k) = min(Vout(idx));

    Vout_ripple(k) = Vout_max(k) - Vout_min(k);

    fprintf('C = %.0f uF | Ripple = %.2f mV\n', ...
        C*1e6, Vout_ripple(k)*1000);

end

%% 4. Results table

Error_percent = abs(Vout_ripple - Vout_theory) ...
    ./ Vout_theory * 100;

results = table( ...
    C_values(:)*1e6, ...
    Vout_theory(:)*1000, ...
    Vout_ripple(:)*1000, ...
    Vout_avg(:), ...
    Error_percent(:), ...
    'VariableNames', ...
    {'C_uF','Theory_mV','Simulation_mV', ...
     'AverageVoltage_V','Error_percent'});

disp(' ');
disp('===== CAPACITANCE ANALYSIS RESULTS =====');
disp(results);

%% 5. Create results folder

resultsFolder = 'Results';

if ~exist(resultsFolder, 'dir')
    mkdir(resultsFolder);
end

%% 6. Plot theoretical vs simulated ripple

fig1 = figure('Color','w');

plot(C_values*1e6, Vout_theory*1000, '-o', ...
    'LineWidth', 1.5);
hold on;

plot(C_values*1e6, Vout_ripple*1000, '--s', ...
    'LineWidth', 1.5);

grid on;

xlabel('Capacitance [uF]');
ylabel('Voltage Ripple [mV]');
title('Influence of Capacitance on Output Voltage Ripple');

legend('Theoretical', 'Simulated', ...
    'Location', 'northeast');

exportgraphics(fig1, ...
    fullfile(resultsFolder, 'capacitance_analysis.png'), ...
    'Resolution', 300);

%% 7. Plot average output voltage

fig2 = figure('Color','w');

plot(C_values*1e6, Vout_avg, '-o', ...
    'LineWidth', 1.5);

grid on;

xlabel('Capacitance [uF]');
ylabel('Average Output Voltage [V]');
title('Influence of Capacitance on Average Output Voltage');

exportgraphics(fig2, ...
    fullfile(resultsFolder, 'capacitance_average_voltage.png'), ...
    'Resolution', 300);

%% 8. Save numerical results

writetable(results, ...
    fullfile(resultsFolder, 'capacitance_results.csv'));

disp(' ');
disp('Capacitance analysis completed successfully.');
