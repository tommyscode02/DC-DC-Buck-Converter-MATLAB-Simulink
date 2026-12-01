
%% Buck Converter - Inductance Analysis
% MATLAB/Simulink R2025b

clc;
close all;

L_values = [47 120 220 470] * 1e-6;

IL_ripple = zeros(size(L_values));
IL_avg = zeros(size(L_values));

% Set simulation model
model = 'buck';
load_system(model);

for k = 1:length(L_values)

    L = L_values(k);

    % Set inductance for this simulation
    simIn = Simulink.SimulationInput(model);
    simIn = simIn.setVariable('L', L);
    simIn = simIn.setModelParameter( ...
        'StopTime', '0.02');

    % Run simulation
    simOut = sim(simIn);

    % Read inductor current
    data = simOut.get('IL_data');

    t = data.Time;
    I = squeeze(data.Data);

    t = t(:);
    I = I(:);

    % Analyze steady-state interval
    idx = t >= 0.015 & t <= 0.020;

    IL_avg(k) = mean(I(idx));
    IL_ripple(k) = max(I(idx)) - min(I(idx));

    fprintf('L = %.0f uH | Ripple = %.4f A\n', ...
        L*1e6, IL_ripple(k));
end

%% Compare simulation with theory

Vin = 24;
Vout = 12;
D = 0.5;
fs = 50e3;

IL_theory = (Vin - Vout)*D ./ (L_values*fs);

results = table( ...
    L_values(:)*1e6, ...
    IL_theory(:), ...
    IL_ripple(:), ...
    IL_avg(:), ...
    'VariableNames', ...
    {'L_uH','Theory_A','Simulation_A','Average_A'});

disp(results);

%% Plot comparison

figure('Color','w');

plot(L_values*1e6, IL_theory, '-o', ...
    'LineWidth', 1.5);
hold on;

plot(L_values*1e6, IL_ripple, '--s', ...
    'LineWidth', 1.5);

grid on;

xlabel('Inductance [uH]');
ylabel('Current Ripple [A]');
title('Influence of Inductance on Current Ripple');

legend('Theoretical', 'Simulated', ...
    'Location', 'northeast');

%% Save results

if ~exist('Results','dir')
    mkdir('Results');
end

exportgraphics(gcf, ...
    fullfile('Results','inductance_analysis.png'), ...
    'Resolution',300);

writetable(results, ...
    fullfile('Results','inductance_results.csv'));
