num_masses = 10;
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


mode_shapes = linspace(1,10,10);
continuous_freq = zeros(1,length(mode_shapes));
discrete_freq = zeros(1,length(mode_shapes));

for i = 1:length(mode_shapes)
    
    [cont_freq, cont_x_list, cont_mode_shape] = wave_modal(string_params, mode_shapes(i));
    [x_pos, y_pos, Ur_mat_mode, omega_Uf] = discrete_modal_analysis(string_params, mode_shapes(i));

    continuous_freq(i) = cont_freq;
    discrete_freq(i) = omega_Uf;

end


figure();

plot(mode_shapes,continuous_freq,'k-o', LineWidth=3);
hold on
plot(mode_shapes,discrete_freq,'r-o', LineWidth=3);
hold off


ax = gca;
ax.FontSize = 16;
ax.XAxis.TickLabelInterpreter = 'Latex';
ax.YAxis.TickLabelInterpreter = 'Latex';

xlabel("Harmonic Number (-)", Interpreter="latex", FontSize=16)
ylabel("Frequency (1/sec)", Interpreter="latex", FontSize=16)
title("Frequency Comparison of Mode Shapes for Continuous and Discrete Models: 10 Masses", Interpreter="latex", FontSize=18)
legend("Continuous", "Discrete", "interpreter", "latex", 'location', 'northwest', FontSize=14)

exportgraphics(gca, 'plots/harmonics_low.png', 'Resolution',300)
