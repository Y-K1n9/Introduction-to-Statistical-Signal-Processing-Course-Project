%% Problem 1: ECG Noise Cancellation using NLMS (ALE)
% Full logic in this file only.

clear; clc; close all;

%% Load signals
load('Signal1a.mat');
load('Signal1b.mat');

x_a = y_new_2(:);
x_b = y_new_1(:);

%% Parameters
mu  = 0.7;
eps = 1e-6;
start_idx = 100; % skip transient

%% Part (a): effect of k0 (p fixed)
p_fixed   = 6;
k0_values = [1, 2, 3, 4, 5, 10, 20, 50];

snr_a_k0 = zeros(size(k0_values));
snr_b_k0 = zeros(size(k0_values));

for i = 1:numel(k0_values)
	k0 = k0_values(i);

	e_a = nlms_ale(x_a, p_fixed, k0, mu, eps);
	e_b = nlms_ale(x_b, p_fixed, k0, mu, eps);

	err_a = x_a - e_a;
	err_b = x_b - e_b;

	snr_a_k0(i) = 10*log10(sum(e_a(start_idx:end).^2) / sum(err_a(start_idx:end).^2));
	snr_b_k0(i) = 10*log10(sum(e_b(start_idx:end).^2) / sum(err_b(start_idx:end).^2));

	figure('Name', sprintf('k0=%d', k0), 'NumberTitle', 'off');
	subplot(2,1,1); plot(x_a, 'Color', [0.6 0.6 0.6]); hold on; plot(e_a, 'b');
	title(sprintf('Signal1a: k0=%d, p=%d', k0, p_fixed)); legend('Noisy','Denoised');
	subplot(2,1,2); plot(x_b, 'Color', [0.6 0.6 0.6]); hold on; plot(e_b, 'r');
	title(sprintf('Signal1b: k0=%d, p=%d', k0, p_fixed)); legend('Noisy','Denoised');
end

%% Part (b): effect of p (k0 fixed)
k0_fixed = 5;
p_values = 2:10;

snr_a_p = zeros(size(p_values));
snr_b_p = zeros(size(p_values));

for i = 1:numel(p_values)
	p = p_values(i);

	e_a = nlms_ale(x_a, p, k0_fixed, mu, eps);
	e_b = nlms_ale(x_b, p, k0_fixed, mu, eps);

	err_a = x_a - e_a;
	err_b = x_b - e_b;

	snr_a_p(i) = 10*log10(sum(e_a(start_idx:end).^2) / sum(err_a(start_idx:end).^2));
	snr_b_p(i) = 10*log10(sum(e_b(start_idx:end).^2) / sum(err_b(start_idx:end).^2));
end

%% Summary plots (minimal)
figure('Name', 'SNR Summary', 'NumberTitle', 'off');
subplot(1,2,1);
plot(k0_values, snr_a_k0, 'b-o', k0_values, snr_b_k0, 'r-o', 'LineWidth', 1.2);
xlabel('k0'); ylabel('SNR (dB)'); title('SNR vs k0 (p=6)'); grid on; legend('Signal1a','Signal1b');

subplot(1,2,2);
plot(p_values, snr_a_p, 'b-o', p_values, snr_b_p, 'r-o', 'LineWidth', 1.2);
xlabel('p'); ylabel('SNR (dB)'); title('SNR vs p (k0=5)'); grid on; legend('Signal1a','Signal1b');

%% Part (c): which is easier to denoise (based on best SNR observed)
score_a = max([snr_a_k0(:); snr_a_p(:)]);
score_b = max([snr_b_k0(:); snr_b_p(:)]);

if score_a > score_b
	easier = 'Signal1a';
else
	easier = 'Signal1b';
end

fprintf('Best SNR observed (Signal1a) = %.2f dB\n', score_a);
fprintf('Best SNR observed (Signal1b) = %.2f dB\n', score_b);
fprintf('Easier to denoise (higher SNR gain): %s\n', easier);
fprintf('Possible reasons: stronger temporal correlation in ECG, higher initial SNR, or less colored noise.\n');

%% Local function: NLMS ALE
function e = nlms_ale(x, p, k0, mu, eps)
	n0 = k0 + 1;
	N  = length(x);
	w  = zeros(p, 1);
	e  = zeros(N, 1);

	for n = (n0 + p):N
		x_ref = x(n - n0 : -1 : n - n0 - p + 1);
		mu_n = mu / (eps + (x_ref' * x_ref));
		d_hat = w' * x_ref;
		e(n) = x(n) - d_hat;
		w = w + 2 * mu_n * e(n) * x_ref;
	end
end
