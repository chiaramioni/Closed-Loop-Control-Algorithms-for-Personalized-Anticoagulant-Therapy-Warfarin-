%% Task 3: Build a MPC for a Linear System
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

%% Controller parameters
PH = 5; % [steps], Ts = 24 h (5-day lookahead window, T=24 h*5=120 h)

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
condensedMatrices=BuildCondendsedMPCmatrices(SystemModel,R,Q,F,f,PH); 
        
% System Dimension
n=size(SystemModel.A,1);
p=size(SystemModel.C,1);
m_input=size(SystemModel.B,2);
m_dist=size(SystemModel.M,2); % we do not have disturbances 

%% Simulation
% Set Parameters
% Simulation Parameters
simulationParameters=loadSimulationParameter;   

% Select one patient: patient#001, patient#002, ..., patient#100    
patientParameters=loadPatientParameter('patient#001'); 

% Simulate 
Ts = simulationParameters.Ts; % sampling time [hour]
sim('simulink_scheme_task32.slx', [0, simulationParameters.T_sim]);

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
legend(h, {'Reference ln(INR)','Measured ln(INR)'},'Location','SE')
ylabel('ln(INR) [dimensionless]')
xlabel('Time [Hours]')
title('Patient #001 INR profile')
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