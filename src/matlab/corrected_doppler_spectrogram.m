% LOAD BINARY FILE
projectRoot = fileparts(fileparts(fileparts(mfilename('fullpath'))));
data_dir = fullfile(projectRoot, 'data', 'raw', 'radar-captures');
file_name = 'breathnorm8.dat';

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
Bw = 750e6; % FMCW Bandwidth
Data = radarData(5:end); % Raw data in I+j*Q format

fs = NTS / Tsweep; % Sampling frequency ADC
record_length = 10; % Length of recording in seconds
nc = record_length / Tsweep; % Number of chirps

% Reshape data into chirps for dual channels
Data_time = reshape(Data, [NTS, 2 * nc]);

Data_Rx_1 = Data_time(:, 1:2:end);
Data_Rx_2 = Data_time(:, 2:2:end);

% Range FFT (1st FFT)
tmp_Rx1 = fftshift(fft(Data_Rx_1), 1);
tmp_Rx2 = fftshift(fft(Data_Rx_2), 1);

Data_range_Rx1(1:NTS/2, :) = tmp_Rx1(NTS/2+1:NTS, :);
Data_range_Rx2(1:NTS/2, :) = tmp_Rx2(NTS/2+1:NTS, :);

% MTI (Moving Target Indicator) Filtering
ns = size(Data_range_Rx1, 2) - 1;
Data_range_Rx1_MTI = zeros(size(Data_range_Rx1, 1), ns);
Data_range_Rx2_MTI = zeros(size(Data_range_Rx2, 1), ns);

[b, a] = butter(4, 0.005, 'high'); % High-pass IIR filter
for k_ind = 1:size(Data_range_Rx1_MTI, 1)
    Data_range_Rx1_MTI(k_ind, 1:ns) = filter(b, a, Data_range_Rx1(k_ind, 1:ns));
    Data_range_Rx2_MTI(k_ind, 1:ns) = filter(b, a, Data_range_Rx2(k_ind, 1:ns));
end

% Remove first range bin due to filtering artifacts
Data_range_Rx1_MTI = Data_range_Rx1_MTI(2:end, :);
Data_range_Rx2_MTI = Data_range_Rx2_MTI(2:end, :);

Data_range_Rx1 = Data_range_Rx1(2:end, :);
Data_range_Rx2 = Data_range_Rx2(2:end, :);

% Compute Range and Time Axes
freq = (-nfft/2 : nfft/2 - 1) * (fs / nfft);  % Corrected FFT frequency axis
range_axis = (freq * 3e8 * Tsweep) / (2 * Bw); % Range axis in meters
time_axis_mti = linspace(0, record_length, size(Data_range_Rx1_MTI, 2)); % Time axis in seconds

% Plot Range-Time Heatmap
figure;
colormap(jet);
imagesc(time_axis_mti, range_axis, 20*log10(abs(Data_range_Rx1_MTI)));
xlabel('Time (sec)');
ylabel('Range (m)');
title('Range-Time Heatmap with MTI');

% Spectrogram Generation
% Select a range bin containing the target (range resolution*bin)
target_range_bin = 3;
Data_target = Data_range_Rx1_MTI(target_range_bin, :); % Extract data for spectrogram

% Spectrogram Parameters
window_size = 256; % Window size for better frequency resolution
overlap = 230; % 90% overlap
nfft = 1024; % Higher number of FFT points for better frequency resolution

% Generate Spectrogram
[s, f, t_raw] = spectrogram(Data_target, window_size, overlap, nfft, fs, 'yaxis');

% Correct the time axis for 10-second recording
t = t_raw * (record_length / max(t_raw)); % Scale time to match 10 seconds

% Shift Doppler frequencies to center 0 Hz
f_shifted = (-nfft/2:nfft/2 - 1)*(fs/nfft); % correctly centered frequency axis
% Direct frequency correction (manual scaling):
scaling_factor = 100; % factor to scale from 30000 Hz to ~300 Hz
f_shifted_corrected = f_shifted / scaling_factor;

s_shifted = fftshift(s, 1); % Shift spectrogram data

% Doppler velocity scaling (corrected)
lambda = 3e8 / fc;
doppler_velocity_corrected = f_shifted_corrected * lambda / 2;


% Plot corrected Doppler Frequency Spectrogram
figure;
imagesc(t, f_shifted_corrected, 20*log10(abs(s_shifted)));
colormap(jet);
colorbar;
xlabel('Time (s)');
ylabel('Doppler Frequency (Hz)');
title('Doppler vs. Time Spectrogram (Frequency)');
set(gca, 'YDir', 'normal');
ylim([-500 500]); % ±500 Hz realistic Doppler range

% Plot corrected Doppler Velocity Spectrogram
figure;
imagesc(t, doppler_velocity_corrected, 20*log10(abs(s_shifted)));
colormap(jet);
colorbar;
xlabel('Time (s)');
ylabel('Velocity (m/s)');
title('Doppler vs. Time Spectrogram (Velocity)');
set(gca, 'YDir', 'normal');
ylim([-3 3]); % ±3 m/s realistic Doppler velocity range

% figure;
% imagesc(t, f_shifted, 20*log10(abs(s_shifted)));
% colormap(gray); % 设为灰度
% colorbar;
% xlabel('Time (s)');
% ylabel('Doppler Frequency (Hz)');
% title('');
% set(gca, 'YDir', 'normal');
% axis off;             % 去掉坐标轴
% set(gca, 'Units', 'normalized', 'Position', [0 0 1 1]);
% set(gca, 'LooseInset', get(gca,'TightInset'));
% set(gca, 'Visible', 'off');
%colorbar('off');      % 去掉色标
