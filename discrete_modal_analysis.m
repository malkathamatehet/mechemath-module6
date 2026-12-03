function [x_pos, y_pos, Ur_mat_mode, omega_Uf] = discrete_modal(string_params, mode_num)
    
    num_masses = string_params.n;
    string_length = string_params.L;
    dx = string_params.dx;

    [M_mat, K_mat] = construct_2nd_order_matrices(string_params);
    [Ur_mat,lambda_mat] = eig(K_mat,M_mat);

    freqs = sqrt(lambda_mat);

    amplitude_Uf = 1;

    omega_Uf = freqs(mode_num, mode_num);

    %list of x points (including the two endpoints)
    xlist = linspace(0,string_length,num_masses+2);
    Uf_func = @(t_in) amplitude_Uf*cos(omega_Uf*t_in);
    dUfdt_func = @(t_in) -omega_Uf*amplitude_Uf*sin(omega_Uf*t_in);

    string_params.Uf_func = Uf_func;
    string_params.dUfdt_func = dUfdt_func;

    %load string_params into rate function
    my_rate_func = @(t_in,V_in) string_rate_func01(t_in,V_in,string_params);

    %initial conditions
    U0 = zeros(num_masses, 1);
    dUdt0 = zeros(num_masses,1);
    V0 = [U0;dUdt0];

    tau = 2*pi/omega_Uf;
    % tspan = [0 20];
    tspan = linspace(0,30*tau,1001);

    %run the integration
    [tlist,Vlist] = ode45(my_rate_func,tspan,V0);
    
    t_length = length(tlist);

    for i = 1:num_masses
        x_pos(:,i) = ones(t_length,1) * i*dx;
    end
    x_pos = [zeros(t_length,1), x_pos];
    x_pos = [x_pos, ones(t_length,1) * (num_masses+1)*dx];

    y_pos = [zeros(t_length,1), Vlist(:,1:num_masses)];
    y_pos = [y_pos, Uf_func(tlist)];


    Ur_mat_mode = [0, Ur_mat(:, mode_num)'];
    Ur_mat_mode = [Ur_mat_mode, 0];
end