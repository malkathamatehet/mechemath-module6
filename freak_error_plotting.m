num_masses = linspace(3,300,100);
freq_error = zeros(1,length(num_masses));

for i = 1:length(num_masses)
    
    total_mass = 1;
    tension_force = 1;
    string_length = 10;
    damping_coeff = 0;
    dx = string_length/(num_masses(i)+1);

    %generate the struct
    string_params = struct();
    string_params.n = num_masses(i);
    string_params.M = total_mass;
    
    string_params.Tf = tension_force;
    string_params.L = string_length;
    string_params.c = damping_coeff;
    string_params.dx = dx;
    
    mode_num = 3;
    
    [cont_freq, cont_x_list, cont_mode_shape] = wave_modal(string_params, mode_num);
    [x_pos, y_pos, Ur_mat_mode, omega_Uf] = discrete_modal_analysis(string_params, mode_num);

    freq_error(i) = abs(cont_freq - omega_Uf);

end

figure();
plot(num_masses, freq_error)


figure(1);

string_plot = plot(num_masses,freq_error,'k-', LineWidth=3);

ax = gca;
ax.FontSize = 16;
ax.XAxis.TickLabelInterpreter = 'Latex';
ax.YAxis.TickLabelInterpreter = 'Latex';

yscale log

xlabel("Number of Masses (-)", Interpreter="latex", FontSize=16)
ylabel("Frequency Error (1/sec)", Interpreter="latex", FontSize=16)
title("Frequency Approximation Error Between Continuous and Discrete Models", Interpreter="latex", FontSize=18)

exportgraphics(gca, 'plots/frequency_error.png', 'Resolution',300)
