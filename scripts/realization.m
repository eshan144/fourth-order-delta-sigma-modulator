clear;
clc;
close all;

run('parameters.m');

% Chosen architecture
order = 4;
OSR   = 64;
opt   = 1;

% Synthesize NTF
ntf = synthesizeNTF(order,OSR,opt,Hinf);

% ---------------- CIFB ----------------
[a_cifb,g_cifb,b_cifb,c_cifb] = realizeNTF(ntf,'CIFB');
ABCD_cifb = stuffABCD(a_cifb,g_cifb,b_cifb,c_cifb,'CIFB');

fprintf('\n---------------- CIFB ----------------\n');

fprintf('a_cifb = \n');
disp(a_cifb);

fprintf('g_cifb = \n');
disp(g_cifb);

fprintf('b_cifb = \n');
disp(b_cifb);

fprintf('c_cifb = \n');
disp(c_cifb);

fprintf('ABCD_cifb = \n');
disp(ABCD_cifb);

% ---------------- CIFF ----------------
[a_ciff,g_ciff,b_ciff,c_ciff] = realizeNTF(ntf,'CIFF');
ABCD_ciff = stuffABCD(a_ciff,g_ciff,b_ciff,c_ciff,'CIFF');

fprintf('\n---------------- CIFF ----------------\n');

fprintf('a_ciff = \n');
disp(a_ciff);

fprintf('g_ciff = \n');
disp(g_ciff);

fprintf('b_ciff = \n');
disp(b_ciff);

fprintf('c_ciff = \n');
disp(c_ciff);

fprintf('ABCD_ciff = \n');
disp(ABCD_ciff);

% Save everything for later use
save('order4_osr64_opt1.mat', ...
    'order','OSR','opt','ntf', ...
    'a_cifb','g_cifb','b_cifb','c_cifb','ABCD_cifb', ...
    'a_ciff','g_ciff','b_ciff','c_ciff','ABCD_ciff');