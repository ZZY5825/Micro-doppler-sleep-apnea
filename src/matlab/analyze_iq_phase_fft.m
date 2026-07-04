% LOAD BINARY FILE
projectRoot = fileparts(fileparts(fileparts(mfilename('fullpath'))));
data_dir = fullfile(projectRoot, 'data', 'raw', 'radar-captures');
file_name = 'apnea7.dat';

fullFileName = fullfile(data_dir, file_name);

fileID = fopen(fullFileName, 'r');
dataArray = textscan(fileID, '%f');
fclose(fileID);
radarData = dataArray{1};
clearvars fileID dataArray ans;

% Parameters
fc = radarData(1); % Center frequency
Tsweep = radarData(2) / 1000; % Sweep time in sec (converted from ms)
NTS = radarData(3); % Number of time samples per sweep
Bw = radarData(4); % FMCW Bandwidth
Data = radarData(5:end); % Raw data in I+j*Q format

fs = NTS / Tsweep; % Sampling frequency ADC
record_length = 10; % Length of recording in seconds
nc = record_length / Tsweep; % Number of chirps

% Reshape data into chirps and do range FFT (1st FFT)
Data_time = reshape(Data, [NTS, 2*nc]); 
Data_Rx_1 = Data_time(:, 1:2:end);
Data_Rx_2 = Data_time(:, 2:2:end);

% Range FFT (1st FFT)
tmp_Rx1 = fftshift(fft(Data_Rx_1), 1);
tmp_Rx2 = fftshift(fft(Data_Rx_2), 1);

Data_range_Rx1(1:NTS/2, :) = tmp_Rx1(NTS/2+1:NTS, :);
Data_range_Rx2(1:NTS/2, :) = tmp_Rx2(NTS/2+1:NTS, :);

% Choose target range bin for phase extraction
target_range_bin = 2; % Adjust as needed
I_signal = real(Data_range_Rx1(target_range_bin, :)); % Extract I component
Q_signal = imag(Data_range_Rx1(target_range_bin, :)); % Extract Q component

% Compute phase and unwrap
phase_signal = atan2(Q_signal, I_signal); % Compute phase
phase_unwrapped = unwrap(phase_signal); % Unwrap phase to remove jumps

% Remove DC component (mean subtraction)
phase_unwrapped = phase_unwrapped - mean(phase_unwrapped);

% Apply high-pass filter (to remove slow variations)
[b, a] = butter(1, 0.01, 'high'); % 1st-order Butterworth filter, 0.01 normalized cutoff
phase_filtered = filtfilt(b, a, phase_unwrapped);

% Apply a Hamming window to reduce spectral leakage
N = length(phase_filtered);
window = hamming(N)';
phase_windowed = phase_filtered .* window;

% Generate time axis
time_axis = linspace(0, record_length, length(phase_unwrapped));

% Plot phase variation over time
figure;
plot(time_axis, phase_unwrapped);
xlabel('Time (s)');
ylabel('Phase (radians)');
title('Phase Variation Over Time (Rx1, Range Bin 2)');
grid on;

%% FOURIER TRANSFORM ANALYSIS
f_axis = (-N/2:N/2-1) * (fs/N); % Frequency axis

% Compute FFT of the phase signal
phase_fft = fftshift(fft(phase_windowed, N));

% Plot magnitude spectrum of the phase signal
figure;
plot(f_axis, abs(phase_fft)); 
xlabel('Frequency (Hz)');
ylabel('Magnitude');
title('Fourier Transform of IQ Phase Signal (Filtered & Windowed)');
grid on;
xlim([0, max(f_axis)/2]); % Focus on positive frequencies
