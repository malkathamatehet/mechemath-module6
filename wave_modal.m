function [freq, x_list, mode_shape] = wave_modal(string_params, mode_num)

    rho = string_params.M / string_params.L;
    c = sqrt(string_params.Tf / rho);
    freq = c*(pi*mode_num)/string_params.L;

    x_list = linspace(0,string_params.L,1000);
    mode_shape = sin((pi*mode_num)/string_params.L * x_list);

end