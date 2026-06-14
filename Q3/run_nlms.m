function [mse, flat_y_pred] = run_nlms(y, p, M, learnPerc)
    L = round(length(y)/M);
    y_pred_complete = cell(M, 1);
    
    beta = 0.5; 
    for k=1:M
        if k == M 
            b_end = length(y);
        else 
            b_end = k*L;
        end
        w = zeros(p, 1);
        split_idx = round(learnPerc*L) + (k-1)*L+1;
        buffer = zeros(p, 1);
        this_block_len = b_end - ((k-1)*L+1) + 1;
        y_pred = zeros(this_block_len, 1);
        eps = 1e-4;
        
        % Learning Phase
        % During this phase, we update 'w' at every step.
        for n = (k-1)*L+1:split_idx
            x_n = buffer; % Past p samples
            d_n = y(n); % Current actual sample
            
            % Prediction
            y_hat = w'*x_n;
            err = d_n - y_hat;
            
            % NLMS Update
            norm_x = (x_n'*x_n) + eps;
            w = w + (beta/norm_x)*err*x_n;
            
            % Updating buffer and prediction vector for next step
            buffer = [d_n; buffer(1:end-1)];
            y_pred(n - (k-1)*L) = y_hat;
        end
 
        % We stop updating 'w'. The filter weights get frozen  
        fprintf('Learning complete. Weights are now fixed.\n');
        
        % Prediction Phase
        % We use the frozen 'w' and try to predict the rest of signal
        for n = (split_idx + 1):b_end
            x_n = buffer;
            
            % Prediction
            y_hat = w'*x_n;
            
            buffer = [y(n); buffer(1:end-1)];
            
            y_pred(n - (k-1)*L) = y_hat;
        end
        y_pred_complete{k} = y_pred;
    end
    flat_y_pred = cell2mat(y_pred_complete);
    mse = mean((y(1:length(flat_y_pred)) - flat_y_pred).^2);
end