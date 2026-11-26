%% Final Project: Task 3.3
% MPC control for population

clear all; close all; clc
addpath(genpath('Sources'))

%% System Model used by MPC
SystemModel = LoadLinearINRModel();

A = SystemModel.A;
B = SystemModel.B;
C = SystemModel.C;
D = SystemModel.D;

% Input constraints
u_min = 0;
u_max = 50; % [mg]

%% Controller parameters (MPC tuning from Task 3.2)
PH = 5;     % [steps], Ts = 24 h (5-day lookahead window, T=24 h*5=120 h)

% Cost weights
Q = 2;      
R = 0.01;   

% Reference input
u_0 = 0; % penalization of the norm

% Constraints  
F = [-1;
      1];
f = [-u_min;
      u_max];

%% Condensing
condensedMatrices = BuildCondendsedMPCmatrices(SystemModel, R, Q, F, f, PH); 
        
% System Dimensions
n = size(SystemModel.A, 1);
p = size(SystemModel.C, 1);
m_input = size(SystemModel.B, 2);

%% Simulation Parameters
simulationParameters = loadSimulationParameter;
Ts = simulationParameters.Ts; % sampling time [hour] (24h)
T_sim = simulationParameters.T_sim;

%% Simulate Population (Spaghetti Plot Generation)
figure
ax(1) = subplot(211); hold on; grid on;
ax(2) = subplot(212); hold on; grid on;

for i = 1:100
    % Patient definition
    patientName = sprintf('patient#%03d', i);
    patientParameters = loadPatientParameter(patientName);
    
    % Simulate
    sim('simulink_scheme_task32.slx', [0, simulationParameters.T_sim]);
    
    % Dynamically allocate matrices on the first iteration
    if i == 1
        ln_INR_all = zeros(length(ln_INR.time), 100);
        dose_all = zeros(length(warfarin_dose.time), 100); 
    end
    
    ln_INR_all(:,i) = ln_INR.signals.values;
    dose_all(:,i) = warfarin_dose.signals.values;
        
    % Visualization inside loop
    stairs(ax(1), ln_INR.time, ln_INR.signals.values,'Linewidth', 0.8);
    stairs(ax(2), warfarin_dose.time, warfarin_dose.signals.values, 'Linewidth', 0.8);
end

% Post-Loop Formatting for Spaghetti Plots
% Upper Plot (ln_INR)
plot(ax(1), [ln_INR.time(1) ln_INR.time(end)],[log(2) log(2)],'r-','LineWidth', 1.2)
plot(ax(1), [ln_INR.time(1) ln_INR.time(end)],[log(3) log(3)],'r-','LineWidth', 1.2)
plot(ax(1), [ln_INR.time(1) ln_INR.time(end)],[log(2.5) log(2.5)], '--k', 'Linewidth', 1.5)
ylim(ax(1), [0 2])
ylabel(ax(1), 'ln(INR) [dimensionless]')
xlabel(ax(1), 'Time [Hours]')
title(ax(1), 'Population ln(INR) Profiles under MPC (Spaghetti Plot)')
grid on 
legend(ax(1), {'Model ln(INR)'},'Location','SE')

% Lower Plot (Dose)
ylabel(ax(2), 'Dose [mg]')
xlabel(ax(2), 'Time [Hours]')   
title(ax(2), 'Population Warfarin Dosage under MPC')
legend('Warfarin Dose','Location','NE')
linkaxes(ax, 'x')

%% Compute mean ln(INR) profile

ln_INR_mean = mean(ln_INR_all, 2);
ln_INR_min  = min(ln_INR_all, [], 2);
ln_INR_max  = max(ln_INR_all, [], 2);
ln_INR_std  = std(ln_INR_all, 0, 2);

dose_mean = mean(dose_all, 2);
dose_min  = min(dose_all, [], 2);
dose_max  = max(dose_all, [], 2);
dose_std  = std(dose_all, 0, 2);

%% Visualization
% ln(INR)
figure
subplot(211)
hold on
grid on

stairs(ln_INR.time, ln_INR_mean, 'b-', 'LineWidth', 1.2)

[t_plot, low_bound] = stairs(ln_INR.time, ln_INR_mean - ln_INR_std);
[~, up_bound] = stairs(ln_INR.time, ln_INR_mean + ln_INR_std);

fill([t_plot; flipud(t_plot)], [low_bound; flipud(up_bound)],'b','FaceAlpha', 0.3);

plot([ln_INR.time(1) ln_INR.time(end)], [log(2) log(2)], 'k')
plot([ln_INR.time(1) ln_INR.time(end)], [log(3) log(3)], 'k')
plot([ln_INR.time(1) ln_INR.time(end)], [log(2.5) log(2.5)], '--k')


ylim([0 2])
ylabel('ln(INR) [dimensionless]')
xlabel('Time [Hours]')
legend('Model ln(INR)', 'Mean ln(INR)')

%% Warfarin dose
subplot(212)
hold on
grid on

[t_plot, low_bound] = stairs(warfarin_dose.time, dose_mean - dose_std);
[~, up_bound] = stairs(warfarin_dose.time, dose_mean + dose_std);
fill([t_plot; flipud(t_plot)], [low_bound; flipud(up_bound)],'b','FaceAlpha', 0.3);
stairs(warfarin_dose.time, dose_mean, 'b', 'LineWidth', 1.5)

ylabel('Dose [mg]')
xlabel('Time [Hours]')
legend('Warfarin Dose')
ylim([0 4])