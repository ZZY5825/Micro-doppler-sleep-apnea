% Define SNR range and corresponding accuracy values
SNR_dB = 0:5:60;  % x-axis: SNR values from 0dB to 60dB
accuracy = [0, 0, 0, 0, 42, 48, 66, 73, 88, 90, 90, 93, 93];  % y-axis: Accuracy in %

% Plotting
figure;
plot(SNR_dB, accuracy, '-o', 'LineWidth', 2, 'MarkerSize', 6);
grid on;

% Axis labels and title
xlabel('SNR (dB)');
ylabel('Accuracy (%)');
title('Classification Accuracy vs. SNR');
ylim([0 100]);

% Optional: add data labels
for i = 1:length(SNR_dB)
    text(SNR_dB(i), accuracy(i)+2, sprintf('%d%%', accuracy(i)), 'HorizontalAlignment','center');
end
