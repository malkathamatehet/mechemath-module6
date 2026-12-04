num_masses = 8;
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

mode_num = 7;

[cont_freq, cont_x_list, cont_mode_shape] = wave_modal(string_params, mode_num);
[x_pos, y_pos, Ur_mat_mode, omega_Uf] = discrete_modal_analysis(string_params, mode_num);

% Ur_mat_mode = Ur_mat_mode*(norm(cont_mode_shape)/norm(Ur_mat_mode));

if Ur_mat_mode(2) * cont_mode_shape(2) < 0
    Ur_mat_mode = -Ur_mat_mode;
end



    fig1=figure(1);
    tcl = tiledlayout(2, 1);
 
    nexttile(tcl);

    string_plot = plot(x_pos(1,:),Ur_mat_mode,'k-', LineWidth=3);
    hold on;
    mass_plot = scatter(x_pos(1,2:(num_masses+1)), Ur_mat_mode(2:(num_masses+1)), 200, 'r', 'filled');

    ymax = max(max(abs(y_pos)));

    xlim([0,string_length]);
    % ylim(1.1*[-ymax,ymax]);
    ylim([-3,3])

    ax = gca;
    ax.FontSize = 16;
    ax.XAxis.TickLabelInterpreter = 'Latex';
    ax.YAxis.TickLabelInterpreter = 'Latex';

    xlabel("x (-)", Interpreter="latex", FontSize=16)
    ylabel("y (-)", Interpreter="latex", FontSize=16)
    title("Discrete Mode Shape: Mode 7", Interpreter="latex", FontSize=18)

    hold off;

    nexttile(tcl);
    hold on;

    mode_plot_cont = plot(cont_x_list,cont_mode_shape,'k-', LineWidth=3);
    axis([0 string_length -3 3]);


    ax = gca;
    ax.FontSize = 16;
    ax.XAxis.TickLabelInterpreter = 'Latex';
    ax.YAxis.TickLabelInterpreter = 'Latex';

    xlabel("x (-)", Interpreter="latex", FontSize=16)
    ylabel("y (-)", Interpreter="latex", FontSize=16)
    title("Continuous Mode Shape: Mode 7", Interpreter="latex", FontSize=18)
    hold off;

    sgtitle("Comparison of Continuous and Discrete Mode Shapes: 8 Masses", "interpreter", "latex", FontSize=20)

    exportgraphics(fig1, 'plots/disc_cont_comparison_low_mass.png', 'Resolution',300) 


