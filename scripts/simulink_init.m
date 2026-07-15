clear;
clc;
close all;

% Design parameters
BW   = 10e6;
OSR  = 64;
fs   = 2*BW*OSR;
Ts   = 1/fs;

% Input tone parameters
N    = 16384;      % 2^14
fin  = 13;         % coherent tone bin
amp  = 0.6;        % chosen operating amplitude

% CIFB coefficients (4th order, OSR=64, opt=1)
a1 = 0.0061;
a2 = 0.0647;
a3 = 0.3072;
a4 = 0.8065;

g1 = 0.0003;
g2 = 0.0018;

% Input sequence
n = 0:N-1;
u = amp*sin(2*pi*fin*n/N);

% Time vector for Simulink From Workspace block
t = (0:N-1)'*Ts;

% Simulink input format: [time, value]
u_sim = [t u(:)];

% Put useful vars in workspace
assignin('base','BW',BW);
assignin('base','OSR',OSR);
assignin('base','fs',fs);
assignin('base','Ts',Ts);
assignin('base','N',N);
assignin('base','fin',fin);
assignin('base','amp',amp);

assignin('base','a1',a1);
assignin('base','a2',a2);
assignin('base','a3',a3);
assignin('base','a4',a4);
assignin('base','g1',g1);
assignin('base','g2',g2);

assignin('base','u',u);
assignin('base','t',t);
assignin('base','u_sim',u_sim);

fprintf('Simulink init complete.\n');
fprintf('fs   = %.3e Hz\n', fs);
fprintf('Ts   = %.3e s\n', Ts);
fprintf('N    = %d\n', N);
fprintf('fin  = %d\n', fin);
fprintf('amp  = %.2f\n', amp);