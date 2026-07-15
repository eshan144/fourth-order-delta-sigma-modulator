clear;
clc;
close all;

%% Chosen final architecture
order = 4;
OSR   = 64;
opt   = 1;
Hinf  = 1.5;

%% Build the chosen NTF ONCE
ntf = synthesizeNTF(order, OSR, opt, Hinf);

%% Simulation parameters
N   = 16384;
fin = 13;
n   = 0:N-1;

%% Amplitude sweep
amps  = [0.05 0.10 0.20 0.30 0.40 0.50 0.60 0.70 0.80 0.90];
nlevs = [2 4 8 16];

%% Results storage
results = [];

for i = 1:length(nlevs)

    nlev = nlevs(i);

    fprintf('\n====================================================\n');
    fprintf('Testing quantizer levels nlev = %d\n', nlev);
    fprintf('====================================================\n');

    best_sqnr = -Inf;
    best_amp  = NaN;

    for j = 1:length(amps)

        amp = amps(j);

        fprintf('\nRunning nlev = %d, amp = %.2f\n', nlev, amp);

        %% Input tone
        u = amp*sin(2*pi*fin*n/N);

        %% DSM simulation
        v = simulateDSM(u, ntf, nlev);
        v = v(:).';   % row vector for FFT

        %% FFT-based SQNR
        window = hann(N)';
        V = fft(v .* window);
        P = abs(V(1:N/2)).^2;

        %% Find signal bin automatically
        [~, peak_bin] = max(P(2:end));
        peak_bin = peak_bin + 1;

        %% In-band bins
        inband_bins = floor(N/(2*OSR));

        %% Signal power
        signal_bins = max(2,peak_bin-2):min(inband_bins,peak_bin+2);
        signal_power = sum(P(signal_bins));

        %% Noise power
        noise_bins = setdiff(2:inband_bins, signal_bins);
        noise_power = sum(P(noise_bins));

        %% SQNR
        SQNR = 10*log10(signal_power/noise_power);

        fprintf('Peak bin = %d, SQNR = %.2f dB\n', peak_bin, SQNR);

        %% Save row
        results = [results;
            nlev amp SQNR peak_bin];

        %% Track best operating point for this nlev
        if SQNR > best_sqnr
            best_sqnr = SQNR;
            best_amp  = amp;
        end
    end

    fprintf('\nBest result for nlev=%d --> amp=%.2f, SQNR=%.2f dB\n', ...
        nlev, best_amp, best_sqnr);
end

%% Full results table
T_all = array2table(results, ...
    'VariableNames', {'NLevels','Amplitude','SQNR_dB','PeakBin'});

disp(' ');
disp('All multibit comparison results');
disp(T_all);

%% Summary table: best SQNR per nlev
summary = [];
for i = 1:length(nlevs)
    idx = T_all.NLevels == nlevs(i);
    [best_sqnr, m] = max(T_all.SQNR_dB(idx));
    amps_this = T_all.Amplitude(idx);
    best_amp  = amps_this(m);

    summary = [summary;
        nlevs(i) best_amp best_sqnr];
end

T_summary = array2table(summary, ...
    'VariableNames', {'NLevels','BestAmplitude','PeakSQNR_dB'});

disp(' ');
disp('Summary of best SQNR for each quantizer level');
disp(T_summary);

%% Plot SQNR vs amplitude
figure;
hold on;
grid on;

for i = 1:length(nlevs)
    idx = T_all.NLevels == nlevs(i);
    plot(T_all.Amplitude(idx), T_all.SQNR_dB(idx), '-o', 'LineWidth', 1.5);
end

xlabel('Input amplitude');
ylabel('SQNR (dB)');
title('SQNR vs Amplitude for Different Quantizer Levels (Fixed NTF)');
legend('nlev=2','nlev=4','nlev=8','nlev=16','Location','best');