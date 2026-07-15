clearvars -except out v
clc;
close all;

% Parameters
OSR = 64;

% Get Simulink output
if exist('out','var') && isprop(out,'v')
    v = out.v;
elseif exist('v','var')
    v = v;
else
    error('Could not find Simulink output v or out.v in workspace.');
end

v = v(:);
N = length(v);

fprintf('Length of v = %d\n', N);
fprintf('min(v) = %f\n', min(v));
fprintf('max(v) = %f\n', max(v));
fprintf('mean(v) = %f\n', mean(v));

% FFT
window = hann(N);
vw = v .* window;

V = fft(vw);
P = abs(V).^2;
P = P(1:N/2);

f = (0:N/2-1)/N;

figure;
plot(f,10*log10(P/max(P)));
grid on;
xlabel('Normalized Frequency');
ylabel('Magnitude (dB)');
title('Simulink DSM Output Spectrum');

% Find signal bin automatically
[~,peak_bin] = max(P(2:end));
peak_bin = peak_bin + 1;

fprintf('Detected peak bin = %d\n', peak_bin);

% In-band SQNR
inband_bins = floor(N/(2*OSR));

signal_bins = max(2,peak_bin-2):min(inband_bins,peak_bin+2);
signal_power = sum(P(signal_bins));

noise_bins = setdiff(2:inband_bins, signal_bins);
noise_power = sum(P(noise_bins));

SQNR = 10*log10(signal_power/noise_power);

fprintf('Signal power = %e\n', signal_power);
fprintf('Noise power  = %e\n', noise_power);
fprintf('SQNR         = %.2f dB\n', SQNR);