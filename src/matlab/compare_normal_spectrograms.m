projectRoot = fileparts(fileparts(fileparts(mfilename('fullpath'))));
data_dir = fullfile(projectRoot, 'data', 'raw', 'radar-captures');
file_names = {'breathnorm6.dat', 'breathnorm7.dat', 'breathnorm8.dat', 'breathnorm9.dat'}; % List your data files
num_files = length(file_names);

figure; % Initialize a figure for subplots

for idx = 1:num_files
    fullFileName = fullfile(data_dir, file_names{idx});

    fileID = fopen(fullFileName, 'r');
    radarData = cell2mat(textscan(fileID, '%f'));
    fclose(fileID);

    % Extract Parameters
    fc = radarData(1);
    Tsweep = radarData(2) / 1000; % Convert from ms to seconds
    NTS = radarData(3);
    Bw = radarData(4);
    Data = radarData(5:end);

    fs = NTS / Tsweep; 
    record_length = 10; % in seconds
    nc = record_length / Tsweep; 

    % Reshape data for dual channels
    Data_time = reshape(Data, [NTS, 2 * nc]);
    Data_Rx_1 = Data_time(:, 1:2:end);

    % Range FFT
    tmp_Rx1 = fftshift(fft(Data_Rx_1), 1);
    Data_range_Rx1 = tmp_Rx1(NTS/2+1:end, :);

    % MTI Filtering
    ns = size(Data_range_Rx1, 2) - 1;
    [b, a] = butter(4, 0.005, 'high');
    Data_range_MTI = filter(b, a, Data_range_Rx1, [], 2);

    % Select the target range bin
    target_range_bin = 3; % Adjust based on your data
    Data_target = Data_range_MTI(target_range_bin, :);

    % Spectrogram Parameters
    window_size = 256;
    overlap = 230;
    nfft = 1024;

    % Spectrogram Generation
    [s, f, t_raw] = spectrogram(Data_target, window_size, overlap, nfft, fs, 'yaxis');

    % Correct Time Axis
    t = t_raw * (record_length / max(t_raw));
    scaling_factor = 100;
    f_shifted = (f - fs / 2)/scaling_factor;
    s_shifted = fftshift(s, 1);

    % Plot Spectrogram in subplot
    subplot(ceil(num_files/2), 2, idx);
    imagesc(t, f_shifted, 20*log10(abs(s_shifted)));
    colormap(jet);
    axis xy; % Correct orientation
    xlabel('Time (s)');
    ylabel('Doppler Frequency (Hz)');
    title(sprintf('Spectrogram: %s', file_names{idx}));
    colorbar;
end
