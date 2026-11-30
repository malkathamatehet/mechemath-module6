function modal_string()
    
    mode_num = 3;


    num_masses = 500;
    total_mass = 1;
    tension_force = 1;
    string_length = 10;
    damping_coeff = 0;
    dx = string_length/(num_masses+1);
    

    %generate the struct
    string_params = struct();
    string_params.n = num_masses;
    string_params.M = total_mass;
    
    string_params.Tf = tension_force;
    string_params.L = string_length;
    string_params.c = damping_coeff;
    string_params.dx = dx;

    [M_mat, K_mat] = construct_2nd_order_matrices(string_params);
    [Ur_mat,lambda_mat] = eig(K_mat,M_mat);

    freqs = sqrt(lambda_mat);

    amplitude_Uf = 1;
    omega_Uf = freqs(mode_num, mode_num);

    w_pulse = 1;
    h_pulse = 3;

    %list of x points (including the two endpoints)
    xlist = linspace(0,string_length,num_masses+2);
    Uf_func = @(t_in) triangle_pulse(t_in, w_pulse, h_pulse);
    dUfdt_func = @(t_in) triangle_pulse_derivative(t_in, w_pulse, h_pulse);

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
    
    rho = total_mass / string_length;
    c = sqrt(string_params.Tf / rho);


    Ur_mat_mode = [0, Ur_mat(:, mode_num)'];
    Ur_mat_mode = [Ur_mat_mode, 0];

    
    path = 'C:\Users\mgazit\OneDrive - Olin College of Engineering\MechE Math\mechemath-module6\plots\';
    fname = 'vibrating_string_pulse_traveling_ani.avi';
    input = [path, fname];
    
    writerObj = VideoWriter(input);
    open(writerObj);

    fig1=figure(1);
    set(fig1, 'units', 'pixels','position',[0,0,1440,1080]);
    hold on;

    string_plot = plot(0,0,'k-', LineWidth=10);
    mass_plot = scatter(0, 0, 100, 'red', 'filled');
    % axis([0 5 -3 3]);


    ymax = max(max(abs(y_pos)));

    xlim([0,string_length]);
    ylim(1.1*[-ymax,ymax]);

    ax = gca;
    ax.FontSize = 16;
    ax.XAxis.TickLabelInterpreter = 'Latex';
    ax.YAxis.TickLabelInterpreter = 'Latex';

    xlabel("x (-)", Interpreter="latex", FontSize=16)
    ylabel("y (-)", Interpreter="latex", FontSize=16)
    title("Vibrating String Traveling Wave Animation with Triangle Pulse", Interpreter="latex", FontSize=18)

    hold off;

    tracker = string_length;
    t_ref = 0;

    for i = 1:length(tlist)
        % dist = norm([x_pos(i,3), y_pos(i,3)] - [x_pos(i,4), y_pos(i,4)])

        % if abs(tracker - string_length) < 0.1
        %     dir = -1;
        %     t_ref = tlist(i);
        % elseif abs(tracker) < 0.1
        %     dir = 1;
        %     t_ref = tlist(i);
        % end
        x = string_length-c*tlist(i);%+.5*w_pulse*c;
        x = mod(x,2*string_length);
        if x > string_length
            x = 2*string_length - x;
        end
            
        %tracker = string_length + dir*c*(tlist(i)-t_ref);

        set(string_plot, 'xdata', x_pos(i,:), 'ydata', y_pos(i,:))
        set(mass_plot, 'xdata', x, 'ydata', 0)


        drawnow;

        current_frame = getframe(fig1);

        writeVideo(writerObj, current_frame);
    end
    close(writerObj);
    






end