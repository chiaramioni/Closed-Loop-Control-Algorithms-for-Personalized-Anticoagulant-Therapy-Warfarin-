%% myMPC with Integral Action, WITH constraint u(k) >= 0
function delta_u_MPC = myMPC_task42(tilde_x_k, y0_current, u_prev, condensedMatrices, num_of_input, N)
    %% Reference Trajectory
    % y0_current contains the log reference target, e.g., ln(2.5)
    y0 = kron(ones(N,1), y0_current);
    
    %% Formulate QP Matrices (cost is unchanged)
    H_qp = condensedMatrices.call_BC' * condensedMatrices.call_Q * condensedMatrices.call_BC + condensedMatrices.call_R;
    f_qp = condensedMatrices.call_BC' * condensedMatrices.call_Q * (condensedMatrices.call_AC * tilde_x_k - y0);
    
    %% Build inequality constraint: u(k+i) = u_prev + sum_{j<=i} delta_u(k+j) >= 0
    % L is the lower-triangular cumulative-sum matrix: U_pred = u_prev*ones(N,1) + L*deltaU
    L = tril(ones(N));
    
    % Constraint: U_pred >= 0  ->  -L*deltaU <= u_prev*ones(N,1)
    F_ineq = -L;
    f_ineq = u_prev * ones(N,1);
    
    %% Solve constrained QP (analytical unconstrained solution no longer valid)
    opts = optimoptions('quadprog','Display','off');
    delta_u_sequence = quadprog(H_qp, f_qp, F_ineq, f_ineq, [], [], [], [], [], opts);
    
    %% Extract the First Control Increment
    delta_u_MPC_sequence = reshape(delta_u_sequence, num_of_input, N);
    delta_u_MPC = delta_u_MPC_sequence(:, 1);
end