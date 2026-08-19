%% RC Circuit Modeling and Filter Design
% MATLAB analysis of RC circuit dynamics, frequency response,
% cascaded filters, and audio signal filtering.

clear;
close all;
clc;

%% Part I: RC Circuit Response

% Circuit parameters
R = 1e3;          % Resistance (ohms)
C = 1e-6;         % Capacitance (farads)
V = 5;            % Input voltage (V)

tau = R * C;

tspan = [0 0.01];
Q0 = 0;

%% 1. Capacitor Charge Using ODE45

dQdt = @(t, Q) (C*V - Q) / (R*C);

[t, Q] = ode45(dQdt, tspan, Q0);

figure;
plot(t, Q, 'LineWidth', 2);
xlabel('Time (s)');
ylabel('Charge Q(t) (C)');
title('Capacitor Charging Response');
grid on;


%% 2. Effect of Different Time Constants

tau1 = 5e-3;
tau2 = 20e-3;
tau3 = 50e-3;

dQdt1 = @(t, Q) (C*V - Q) / tau1;
dQdt2 = @(t, Q) (C*V - Q) / tau2;
dQdt3 = @(t, Q) (C*V - Q) / tau3;

[t1, Q1] = ode45(dQdt1, [0 0.1], Q0);
[t2, Q2] = ode45(dQdt2, [0 0.1], Q0);
[t3, Q3] = ode45(dQdt3, [0 0.1], Q0);

figure;
plot(t1, Q1, 'LineWidth', 2);
hold on;
plot(t2, Q2, 'LineWidth', 2);
plot(t3, Q3, 'LineWidth', 2);
xlabel('Time (s)');
ylabel('Charge Q(t) (C)');
title('Capacitor Charging for Different Time Constants');
legend('\tau = 5 ms', '\tau = 20 ms', '\tau = 50 ms');
grid on;


%% 3. Analytical Output Voltage

vout1 = V * (1 - exp(-t1 / tau1));

figure;
plot(t1, vout1, 'LineWidth', 2);
xlabel('Time (s)');
ylabel('V_{out}(t) (V)');
title('RC Circuit Output Voltage');
grid on;


%% 4. Low-Pass and High-Pass Frequency Response

frequencies = logspace(0, 6, 1000);
omega = 2*pi*frequencies;

H_low = 1 ./ sqrt(1 + (omega*R*C).^2);

H_high = (omega*R*C) ./ ...
    sqrt(1 + (omega*R*C).^2);

V_in = 5;

Vout_low = V_in .* H_low;
Vout_high = V_in .* H_high;

figure;

semilogx(frequencies, Vout_low, 'LineWidth', 2);
hold on;
semilogx(frequencies, Vout_high, 'LineWidth', 2);

xlabel('Frequency (Hz)');
ylabel('Output Amplitude (V)');
title('Low-Pass and High-Pass RC Filter Response');
legend('Low-Pass', 'High-Pass');
grid on;


%% 5. Cascaded Filter Magnitude and Phase

tau = R * C;

% Two cascaded high-pass filters
H_high_cascade = ...
    (omega * tau).^2 ./ ...
    (1 + (omega * tau).^2);

phase_high = ...
    2 * (90 - atand(omega * tau));

% Low-pass followed by high-pass
H_band = ...
    (omega * tau) ./ ...
    (1 + (omega * tau).^2);

phase_band = ...
    90 - 2 * atand(omega * tau);

figure;

subplot(2,1,1);

semilogx(frequencies, H_high_cascade, 'LineWidth', 2);
hold on;
semilogx(frequencies, H_band, 'LineWidth', 2);

xlabel('Frequency (Hz)');
ylabel('|H(j\omega)|');
title('Cascaded Filter Magnitude Response');
legend('Two High-Pass Filters', 'Low-Pass + High-Pass');
grid on;

subplot(2,1,2);

semilogx(frequencies, phase_high, 'LineWidth', 2);
hold on;
semilogx(frequencies, phase_band, 'LineWidth', 2);

xlabel('Frequency (Hz)');
ylabel('Phase (degrees)');
title('Cascaded Filter Phase Response');
legend('Two High-Pass Filters', 'Low-Pass + High-Pass');
grid on;


%% Part II: Audio Signal Filtering
% This section requires an audio signal stored in Vsound
% and its sampling frequency Fs.
%
% Example:
% [Vsound, Fs] = audioread('audio_file.wav');

if exist('Vsound', 'var') && exist('Fs', 'var')

    %% 6. Power Spectral Density

    [pxx, f] = pwelch(Vsound, [], [], [], Fs);

    figure;

    plot(f, 10*log10(pxx), 'LineWidth', 1.5);

    xlabel('Frequency (Hz)');
    ylabel('Power/Frequency (dB/Hz)');
    title('Power Spectral Density of Input Audio');
    grid on;


    %% 7. Cascaded Audio Filter

    % Resistance / capacitance values
    R1 = 1e3;
    C1 = 0.106e-6;

    R4 = 16;
    C2 = 19.9e-6;

    % H(s) =
    % (R4*C2*s) /
    % ((R1*C1*s + 1)(R4*C2*s + 1))

    numerator = [R4*C2, 0];

    denominator = ...
        conv([R1*C1, 1], ...
             [R4*C2, 1]);

    sys = tf(numerator, denominator);

    t_audio = ...
        (0:length(Vsound)-1)' / Fs;

    % Simulate filtered output
    vout = lsim(sys, Vsound, t_audio);


    %% 8. Compare Original and Filtered PSD

    [pxx_filtered, f_filtered] = ...
        pwelch(vout, [], [], [], Fs);

    figure;

    plot(f, 10*log10(pxx), 'LineWidth', 1.5);
    hold on;

    plot(f_filtered, ...
        10*log10(pxx_filtered), ...
        'LineWidth', 1.5);

    xlabel('Frequency (Hz)');
    ylabel('Power/Frequency (dB/Hz)');
    title('Original vs. Filtered Audio PSD');
    legend('Original', 'Filtered');
    grid on;

else

    fprintf(['Audio filtering section skipped.\n' ...
        'Load Vsound and Fs before running Part II.\n']);

end
