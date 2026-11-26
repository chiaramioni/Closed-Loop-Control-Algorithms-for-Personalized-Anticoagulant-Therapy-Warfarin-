%% myMPC with Integral Action, no constraints 

function delta_u_MPC = myMPC(tilde_x_k, y0_current, condensedMatrices, num_of_input, N)
    %% Reference Trajectory
    % y0_current contains the log reference target, e.g., ln(2.5)
    y0 = kron(ones(N,1), y0_current);
    
    %% Formulate Unconstrained QP Matrices
    % Hessian Matrix (H)
    H_qp = condensedMatrices.call_BC' * condensedMatrices.call_Q * condensedMatrices.call_BC + condensedMatrices.call_R;
    
    % Linear Cost Vector (f)
    % tilde_x_k is the augmented state [delta_x(k); y(k)] passed from Simulink
    f_qp = condensedMatrices.call_BC' * condensedMatrices.call_Q * (condensedMatrices.call_AC * tilde_x_k - y0);
    
    %% Analytical Unconstrained Solution
    % Instead of quadprog, we use the direct unconstrained matrix minimum calculation: 
    % delta_U* = -H^(-1) * f
    delta_u_sequence = -H_qp \ f_qp;
    
    %% Extract the First Control Increment
    delta_u_MPC_sequence = reshape(delta_u_sequence, num_of_input, size(delta_u_sequence,1)/num_of_input);
    % Extract only the first step move delta_u(k)
    delta_u_MPC = delta_u_MPC_sequence(:, 1);
end