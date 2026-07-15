clear;
clc;
close all;

run('parameters.m');

% Select candidate
order = 4;
OSR   = 64;
opt   = 1;
nlev  = 2;      % start with 1-bit
amp   = 0.6;    % known good operating point
N     = 2^14;
fin   = 13;

n = 0:N-1;
u = amp*sin(2*pi*fin*n/N);

ntf = synthesizeNTF(order,OSR,opt,Hinf);

% CIFB realization
[a_cifb,g_cifb,b_cifb,c_cifb] = realizeNTF(ntf,'CIFB');
ABCD_cifb = stuffABCD(a_cifb,g_cifb,b_cifb,c_cifb,'CIFB');

% CIFF realization
[a_ciff,g_ciff,b_ciff,c_ciff] = realizeNTF(ntf,'CIFF');
ABCD_ciff = stuffABCD(a_ciff,g_ciff,b_ciff,c_ciff,'CIFF');

% Simulate CIFB
[v_cifb, xn_cifb, xmax_cifb, y_cifb] = simulateDSM(u,ABCD_cifb,nlev);

% Simulate CIFF
[v_ciff, xn_ciff, xmax_ciff, y_ciff] = simulateDSM(u,ABCD_ciff,nlev);

% Print max state swings
fprintf('\n========== CIFB ==========\n');
disp('Max absolute state values (CIFB):');
disp(xmax_cifb);

fprintf('\n========== CIFF ==========\n');
disp('Max absolute state values (CIFF):');
disp(xmax_ciff);

% Plot first 1000 samples of states
Ns = 1000;

figure;
plot(xn_cifb(:,1:Ns).','LineWidth',1.2);
grid on;
xlabel('Sample index');
ylabel('State value');
title('CIFB Internal States');
legend('x1','x2','x3','x4');

figure;
plot(xn_ciff(:,1:Ns).','LineWidth',1.2);
grid on;
xlabel('Sample index');
ylabel('State value');
title('CIFF Internal States');
legend('x1','x2','x3','x4');

% Bar plot of max swings
figure;
bar([xmax_cifb(:), xmax_ciff(:)]);
grid on;
xlabel('State index');
ylabel('Maximum absolute value');
title('State Swing Comparison: CIFB vs CIFF');
legend('CIFB','CIFF');