clc;
clear;
close all;
[y, fs] = audioread('Signal3.wav');
y = y(:,1); 

% Q3.a
p_range = 1:2:40; % We test filter order p from 1 to 40
gains_p = zeros(size(p_range));

for i = 1:length(p_range)
    [mse, y_hat] = run_nlms(y, p_range(i), 5, 0.10);
    
    % compression gain = (signal norm)/(error norm)
    signal_norm = norm(y);
    error_norm = norm(y - y_hat);
    gains_p(i) = signal_norm/error_norm;
end

figure;
plot(p_range, gains_p, '-o');
xlabel('Filter Length (p)');
ylabel('Compression Gain');
title('Compression Gain vs Filter Length');
grid on;

% Q3.b
M_range = 2:2:20; % Number of portions
N_range = 0.05:0.05:0.40; % Learning percentage (5% to 40%)

[M_grid, N_grid] = meshgrid(M_range, N_range);
gain_matrix = zeros(size(M_grid));

for i = 1:numel(M_grid)
    curr_M = M_grid(i);
    curr_N = N_grid(i);
    
    [~, y_hat] = run_nlms(y, 11, curr_M, curr_N); % p fixed at optimal order 11
    
    gain_matrix(i) = norm(y)/norm(y - y_hat);
end

figure;
imagesc(M_range, N_range*100, gain_matrix);
set(gca, 'YDir', 'normal');
xlabel('Number of Divisions (M)');
ylabel('Learning Percentage (N %)');
title('Heatmap: Compression Gain for varying M and N');
colorbar;
colormap('hot');