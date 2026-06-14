clear; clc; close all;

load('Signal2.mat');
x = xn(:);
y = yn(:);
N = length(x);
p = 5;

% PART 1: SDAF (Wiener-Hopf) Filter

% Build autocorrelation matrix and cross-correlation vector
Rxx = zeros(p, p);
for i = 1:p
    for j = 1:p
        lag = abs(i - j);
        Rxx(i,j) = mean(x(lag+1:end) .* x(1:end-lag));
    end
end

rxy = zeros(p, 1);
for k = 1:p
    rxy(k) = mean(y(k:end) .* x(1:end-k+1));
end

% Solve Wiener-Hopf equation
w_sdaf = Rxx \ rxy;

% Filter output and error
y_sdaf = filter(w_sdaf, 1, x);
e_sdaf = y - y_sdaf;
mse_sdaf = mean(e_sdaf(p+1:end).^2);

fprintf('SDAF Coefficients:\n');
disp(w_sdaf')
fprintf('SDAF MSE = %.6f\n\n', mse_sdaf);

% Plot
figure;
subplot(2,1,1);
plot(y, 'b'); hold on; plot(y_sdaf, 'r--');
legend('Desired y[n]', 'SDAF output');
title('Part 1: SDAF Output vs Desired (p=5)');
xlabel('n'); ylabel('Amplitude'); grid on;

subplot(2,1,2);
plot(e_sdaf, 'r');
title(sprintf('SDAF Error  (MSE = %.5f)', mse_sdaf));
xlabel('n'); ylabel('e[n]'); grid on;

%  PART 2: RLS Adaptive Filter - Lambda Analysis

lambdas = [0.95, 0.97, 0.99, 0.995, 0.999];
ss_mse  = zeros(length(lambdas), 1);

for li = 1:length(lambdas)
    [~, e_tmp] = rls_filter(x, y, p, lambdas(li));
    ss_mse(li) = mean(e_tmp(ceil(N/2):end).^2);
    fprintf('lambda = %.3f  =>  SS-MSE = %.6f\n', lambdas(li), ss_mse(li));
end

[~, best_idx] = min(ss_mse);
lambda_opt    = lambdas(best_idx);
fprintf('\nOptimal lambda = %.3f\n\n', lambda_opt);

% Plot
figure;
subplot(2,1,1);
hold on;
for li = 1:length(lambdas)
    [~, e_tmp] = rls_filter(x, y, p, lambdas(li));
    plot(movmean(e_tmp.^2, 50), 'DisplayName', sprintf('\\lambda=%.3f', lambdas(li)));
end
yline(mse_sdaf, 'k--', 'DisplayName', 'SDAF MSE');
legend; grid on;
xlabel('n'); ylabel('MSE (smoothed)');
title('Part 2: RLS Learning Curves for Different \lambda');

subplot(2,1,2);
plot(lambdas, ss_mse, 'o-', 'LineWidth', 1.5);
xline(lambda_opt, 'r--', 'DisplayName', sprintf('Optimal \\lambda=%.3f', lambda_opt));
xlabel('Lambda'); ylabel('Steady-state MSE');
title('Steady-State MSE vs Lambda');
legend; grid on;

%  PART 3: Coefficients vs Time (optimal lambda)

[w_hist, e_best] = rls_filter(x, y, p, lambda_opt);

figure;
subplot(2,1,1);
hold on;
for k = 1:p
    plot(w_hist(k,:), 'DisplayName', sprintf('w_%d[n]', k));
end
for k = 1:p
    yline(w_sdaf(k), '--');
end
xlabel('n'); ylabel('Coefficient value');
title(sprintf('Part 3: RLS Coefficients vs Time  (\\lambda = %.3f)', lambda_opt));
legend; grid on;

subplot(2,1,2);
hold on;
for k = 1:p
    plot(w_hist(k,:) - w_sdaf(k), 'DisplayName', sprintf('w_%d - w_{opt}', k));
end
yline(0, 'k');
xlabel('n'); ylabel('Deviation');
title('Deviation of RLS Coefficients from Wiener Solution');
legend; grid on;

%  PART 4: Approximation Accuracy vs Time (p=5)

y_rls      = y - e_best;
rls_ss_mse = mean(e_best(ceil(N/2):end).^2);

fprintf('RLS  SS-MSE = %.6f\n', rls_ss_mse);
fprintf('SDAF MSE    = %.6f\n\n', mse_sdaf);

figure;
subplot(3,1,1);
plot(y, 'b'); hold on;
plot(y_rls, 'r--');
plot(y_sdaf, 'g:');
legend('Desired', 'RLS', 'SDAF');
title('Part 4: Signal Reconstruction'); xlabel('n'); grid on;

subplot(3,1,2);
plot(e_best, 'b'); hold on;
plot(e_sdaf, 'r--');
yline(0, 'k');
legend('RLS error', 'SDAF error');
title('Error Signals'); xlabel('n'); ylabel('e[n]'); grid on;

subplot(3,1,3);
semilogy(movmean(e_best.^2, 60), 'b', 'DisplayName', sprintf('RLS SS-MSE=%.5f', rls_ss_mse));
hold on;
semilogy(movmean(e_sdaf.^2, 60), 'r--', 'DisplayName', sprintf('SDAF MSE=%.5f', mse_sdaf));
xline(N/2, 'k:', 'Steady-state start');
xlabel('n'); ylabel('MSE (log)');
title('Sliding-Window MSE vs Time (window=60)');
legend; grid on;

%  PART 5: Accuracy vs Filter Length p = 1 to 10

p_range    = 1:10;
mse_sdaf_p = zeros(1, 10);
mse_rls_p  = zeros(1, 10);

for pp = p_range
    % SDAF
    Rxx_p = zeros(pp, pp);
    for i = 1:pp
        for j = 1:pp
            lag = abs(i-j);
            Rxx_p(i,j) = mean(x(lag+1:end) .* x(1:end-lag));
        end
    end
    rxy_p = zeros(pp, 1);
    for k = 1:pp
        rxy_p(k) = mean(y(k:end) .* x(1:end-k+1));
    end
    w_p   = Rxx_p \ rxy_p;
    yh_p  = filter(w_p, 1, x);
    e_p   = y - yh_p;
    mse_sdaf_p(pp) = mean(e_p(pp+1:end).^2);

    % RLS
    [~, e_rls_p]  = rls_filter(x, y, pp, lambda_opt);
    mse_rls_p(pp) = mean(e_rls_p(ceil(N/2):end).^2);

    fprintf('p = %2d  |  SDAF MSE = %.6f  |  RLS MSE = %.6f\n', ...
            pp, mse_sdaf_p(pp), mse_rls_p(pp));
end

figure;
semilogy(p_range, mse_sdaf_p, 'ro-', 'LineWidth', 1.5, 'DisplayName', 'SDAF');
hold on;
semilogy(p_range, mse_rls_p,  'bs-', 'LineWidth', 1.5, 'DisplayName', sprintf('RLS (\\lambda=%.3f)', lambda_opt));
xline(5, 'k--', 'p=5');
xlabel('Filter order p'); ylabel('Steady-state MSE');
title('Part 5: MSE vs Filter Order');
legend; grid on; xticks(p_range);


function [w_hist, e_hist] = rls_filter(x, y, p, lambda)
    N      = length(x);
    w      = zeros(p, 1);
    P      = (1/0.01) * eye(p);
    w_hist = zeros(p, N);
    e_hist = zeros(N, 1);

    for n = 1:N
        if n >= p
            xv = x(n:-1:n-p+1);
        else
            xv = [x(n:-1:1); zeros(p-n, 1)];
        end

        e         = y(n) - w' * xv;
        k         = (P * xv) / (lambda + xv' * P * xv);
        w         = w + k * e;
        P         = (P - k * (xv' * P)) / lambda;

        e_hist(n)    = e;
        w_hist(:, n) = w;
    end
end