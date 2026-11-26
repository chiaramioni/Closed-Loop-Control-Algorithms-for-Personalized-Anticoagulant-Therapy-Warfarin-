%% Task 4: MPC with Integral Action, no constraints
clear all; close all; clc
addpath(genpath('Sources'))

%% System Model used by MPC & Augmentation for Integral Action
SystemModel = LoadLinearINRModel();

A = SystemModel.A;
B = SystemModel.B;
C = SystemModel.C;
D = SystemModel.D;
M = SystemModel.M;

% input constraints
u_min = 0;

% Systems dimensions
n = size(A, 1);
p = size(C, 1);
m_input = size(B, 2);

% State-Space Augmentation (Full-Increment Velocity Form)
% Extended State: x_tilde = [delta_x(k); y(k)]
% Extended Input: v(k) = delta_u(k)

% A_aug = [A, 0; C*A, I]
A_aug = [A,  zeros(n, p)
         C*A,    eye(p)];

% B_aug = [B; C*B]
B_aug = [B
         C*B];

% C_aug = [0, I]
C_aug = [zeros(p, n), eye(p)];

% D_aug = 0
D_aug = D;

% M_aug [M; C*M]
M_aug = [M
         C*M];
 
AugmentedModel.A = A_aug;
AugmentedModel.B = B_aug;
AugmentedModel.C = C_aug;
AugmentedModel.D = D_aug;
AugmentedModel.M = M_aug;

%% Controller parameters
PH = 15; % [steps], Ts = 24 h (10-day lookahead window)

% Cost weights
Q = 0.9;  % DA SISTEMARE
R = 0.4; 

% (are not constant, the inputs are managed in myMPC_task42)
F = [];
f = [];

%% Condensing 
condensedMatrices=BuildCondendsedMPCmatrices(AugmentedModel,R,Q,F,f,PH); 

%% Simulation
% Set Parameters
% Simulation Parameters
simulationParameters=loadSimulationParameter;   

% Select one patient: patient#001, patient#002, ..., patient#100    
patientParameters=loadPatientParameter('patient#001'); 

% Simulate 
Ts = simulationParameters.Ts; % sampling time [hour]
sim('simulink_scheme_task42.slx', [0, simulationParameters.T_sim]);


% figure
% Plant Output: INR
ax(1) = subplot(211);
hold on 
reference = log(1)*ones(size(ln_INR.time));
reference(ln_INR.time >= 48) = log(2.5);
h(1) = stairs(ln_INR.time, reference,'--k', 'LineWidth', 1);
h(2) = stairs(ln_INR.time, ln_INR.signals.values, 'Linewidth', 1);

plot([ln_INR.time(1) ln_INR.time(end)],[log(2) log(2)],'k-')
plot([ln_INR.time(1) ln_INR.time(end)],[log(3) log(3)],'k-')
ylim([0 2])
legend(h, {'Reference ln(INR)','measured ln(INR)'},'Location','SE')
ylabel('ln(INR) [dimensionless]')
xlabel('Time [Hours]')
title('Patient #001 ln(INR) profile')
grid on 

% Contorl Input: Warfarin
ax(2) = subplot(212); 
stairs( warfarin_dose.time, warfarin_dose.signals.values, 'Linewidth', 1.5);
ylabel('Dose [mg]')
xlabel('Time [Hours]')   
legend('Warfarin Dose','Location','NE')
title('Patient #001 Dose')
grid on 
linkaxes(ax, 'x')

 %% Simulate Population (Spaghetti Plot Generation)
figure
ax(1) = subplot(211); hold on; grid on;
ax(2) = subplot(212); hold on; grid on;

for i = 1:100
    % Patient definition
    patientName = sprintf('patient#%03d', i);
    patientParameters = loadPatientParameter(patientName);

    % Simulate
    sim(['simulink_scheme_task41.slx'], [0, simulationParameters.T_sim]);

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
plot(ax(1), [ln_INR.time(1) ln_INR.time(end)],[log(2) log(2)],'k-','LineWidth', 0.8)
plot(ax(1), [ln_INR.time(1) ln_INR.time(end)],[log(3) log(3)],'k-','LineWidth', 0.8)

reference = zeros(size(ln_INR.time));
reference(ln_INR.time >= 48) = log(2.5);
stairs(ax(1), ln_INR.time, reference, '--k', 'LineWidth', 1)

ylim(ax(1), [0 1.5])
ylabel(ax(1), 'ln(INR) [dimensionless]')
xlabel(ax(1), 'Time [Hours]')
title(ax(1), 'Population ln(INR) Profiles under MPC (Spaghetti Plot)')
grid on 

% Lower Plot (Dose)
ylabel(ax(2), 'Dose [mg]')
xlabel(ax(2), 'Time [Hours]')   
title(ax(2), 'Population Warfarin Dosage under MPC')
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
stairs([ln_INR.time(1) ln_INR.time(end)], [log(2.5) log(2.5)], '--k')

[t_plot, low_bound] = stairs(ln_INR.time, ln_INR_mean - ln_INR_std);
[~, up_bound] = stairs(ln_INR.time, ln_INR_mean + ln_INR_std);

fill([t_plot; flipud(t_plot)], [low_bound; flipud(up_bound)],'b','FaceAlpha', 0.3);

plot([ln_INR.time(1) ln_INR.time(end)], [log(2) log(2)], 'k')
plot([ln_INR.time(1) ln_INR.time(end)], [log(3) log(3)], 'k')
plot([ln_INR.time(1) ln_INR.time(end)], [log(2.5) log(2.5)], '--k')


ylim([0 1.5])
ylabel('ln(INR) [dimensionless]')
xlabel('Time [Hours]')
legend('Mean', 'Reference')
title('Mean \pm std Population INR Profile')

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
title('Mean Population Warfarin Dose')
ylim([0 6])