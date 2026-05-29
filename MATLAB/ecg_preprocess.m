% ecg_preprocess.m
% This script generates artificial heart pulses explicitly designed to test 
% all corner conditions of the DDD Pacemaker RTL design.

% Configuration
fs = 1000; % Sampling frequency (1000 Hz = 1 ms per sample)
total_duration = 12; % Total 12 seconds of test data
t = 0:(1/fs):(total_duration-(1/fs));
ecg_signal = zeros(1, length(t));

% --- TEST CASE 1: Normal Heartbeat (0 to 3s) ---
% 60 BPM = 1 beat every 1.0s. 
% Expected RTL Behavior: No pacing pulses generated.
for beat_time = 1:1:3
    p_idx = round((beat_time - 0.15) * fs);
    if p_idx > 0, ecg_signal(p_idx:p_idx+20) = 0.2; end
    r_idx = round(beat_time * fs);
    if r_idx > 0, ecg_signal(r_idx:r_idx+10) = 1.0; end
end

% --- TEST CASE 2: Bradycardia (3 to 6s) ---
% No natural beats generated for 3 seconds.
% Expected RTL Behavior: A_PACE and V_PACE should trigger automatically 
% based on the LRL timer (1000ms) and AV Delay timer (150ms).

% --- TEST CASE 3: AV Block (6 to 9s) ---
% Natural P-wave is generated, but the R-wave is missing.
% Expected RTL Behavior: No A_PACE (since natural P-wave was sensed), 
% but V_PACE should trigger 150ms after the P-wave.
for beat_time = 7:1:8
    p_idx = round((beat_time - 0.15) * fs);
    if p_idx > 0, ecg_signal(p_idx:p_idx+20) = 0.2; end
    % Note: No R-wave generated here!
end

% --- TEST CASE 4: Noise/Refractory testing (9 to 12s) ---
% Normal beat, followed by a noise glitch 50ms later (within the 250ms refractory period).
% Expected RTL Behavior: The noise spike must be ignored by the refractory filter,
% and no false pacing should occur.
beat_time = 10.5;
p_idx = round((beat_time - 0.15) * fs);
if p_idx > 0, ecg_signal(p_idx:p_idx+20) = 0.2; end
r_idx = round(beat_time * fs);
if r_idx > 0, ecg_signal(r_idx:r_idx+10) = 1.0; end

% Inject noise (high amplitude glitch) at R-wave time + 0.05s
noise_idx = round((beat_time + 0.05) * fs);
if noise_idx > 0 && noise_idx <= length(ecg_signal)
    ecg_signal(noise_idx:noise_idx+5) = 1.0; % Simulates a false ventricular sense
end

% --- 2. Peak Detection & Feature Extraction ---
% Detect P-waves (amplitude around 0.2)
p_waves = (ecg_signal > 0.1 & ecg_signal < 0.5);

% Detect R-waves (amplitude around 0.8)
r_waves = (ecg_signal > 0.8);

% Convert continuous signals into single trigger pulses (rising edge)
a_sense = [0, diff(p_waves) > 0];
v_sense = [0, diff(r_waves) > 0];

% --- 3. Export to Text File ---
output_file = 'ecg_stimulus.txt';
fid = fopen(output_file, 'w');
if fid == -1
    error('Could not open file for writing.');
end

for i = 1:length(t)
    fprintf(fid, '%d %d\n', a_sense(i), v_sense(i));
end

fclose(fid);
disp(['Generated RTL testing stimulus file: ', fullfile(pwd, output_file)]);
