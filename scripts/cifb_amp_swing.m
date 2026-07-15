clear;
clc;
close all;

run('parameters.m');

% Selected architecture
order = 4;
OSR   = 64;
opt   = 1;
nlev  = 2;   % start with 1-bit CIFB

% Amplitude sweep
amps = [0.05 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9];

% Input / FFT settings
N   = 2^14;
fin = 13;
n   = 0:N-1;

% Synthesize + realize CIFB
ntf = synthesizeNTF(order,OSR,opt,Hinf);
[a,g,b,c] = realizeNTF(ntf,'CIFB');
ABCD = stuffABCD(a,g,b,c,'CIFB');

% Results storage
results = [];

for amp = amps

    fprintf('\n====================================\n');
    fprintf('Amplitude = %.2f\n', amp);
    fprintf('====================================\n');

    % Input tone
    u = amp*sin(2*pi*fin*n/N);

    % Simulate CIFB DSM
    [v, xn, xmax, y] = simulateDSM(u,ABCD,nlev);

    v = v(:).';   % row vector for FFT

    % SQNR calculation
    window = hann(N)';
    V = fft(v .* window);
    V = V(1:N/2);
    P = abs(V).^2;

    inband_bins = floor(N/(2*OSR));

    % find actual tone peak near expected bin
    search_bins = max(2,fin-5):min(inband_bins,fin+5);
    [~,idx_local] = max(P(search_bins));
    peak_bin = search_bins(idx_local);

    signal_bins = max(2,peak_bin-2):min(inband_bins,peak_bin+2);
    signal_power = sum(P(signal_bins));

    noise_bins = setdiff(2:inband_bins, signal_bins);
    noise_power = sum(P(noise_bins));

    SQNR = 10*log10(signal_power/noise_power);

    % Store results
    results = [results;
        amp ...
        SQNR ...
        xmax(:).'];

    % Print
    fprintf('Peak bin = %d\n', peak_bin);
    fprintf('SQNR     = %.2f dB\n', SQNR);
    fprintf('xmax     = [%.4f  %.4f  %.4f  %.4f]\n', ...
        xmax(1), xmax(2), xmax(3), xmax(4));
end

% Table
T = array2table(results, ...
    'VariableNames', ...
    {'Amplitude','SQNR_dB','x1_max','x2_max','x3_max','x4_max'});

disp(' ');
disp('CIFB amplitude sweep results');
disp(T);

% Find best SQNR operating point
[bestSQNR, idxBest] = max(T.SQNR_dB);
bestAmp = T.Amplitude(idxBest);

fprintf('\n====================================\n');
fprintf('Best SQNR operating point\n');
fprintf('====================================\n');
fprintf('Best amplitude = %.2f\n', bestAmp);
fprintf('Best SQNR      = %.2f dB\n', bestSQNR);
fprintf('State maxima   = [%.4f  %.4f  %.4f  %.4f]\n', ...
    T.x1_max(idxBest), T.x2_max(idxBest), T.x3_max(idxBest), T.x4_max(idxBest));

% Plot SQNR vs amplitude
figure;
plot(T.Amplitude, T.SQNR_dB, 'o-','LineWidth',1.5);
grid on;
xlabel('Input amplitude');
ylabel('SQNR (dB)');
title('CIFB SQNR vs Input Amplitude');

% Plot state swings vs amplitude
figure;
plot(T.Amplitude, T.x1_max, 'o-','LineWidth',1.5); hold on;
plot(T.Amplitude, T.x2_max, 'o-','LineWidth',1.5);
plot(T.Amplitude, T.x3_max, 'o-','LineWidth',1.5);
plot(T.Amplitude, T.x4_max, 'o-','LineWidth',1.5);
grid on;
xlabel('Input amplitude');
ylabel('Maximum absolute state value');
title('CIFB State Swing vs Input Amplitude');
legend('x1','x2','x3','x4','Location','northwest');