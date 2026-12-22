function run_import_tests()
% Drives the real import callbacks (MUPET, Sonic Visualizer, Raven) without MATLAB:
%   octave --no-gui --path Tests/octave --eval run_import_tests
% The shims folder replaces the file dialogs, the progress bar and the few MATLAB-only functions the callbacks
% need (tables are plain structs or cells here), so this checks the control flow, the values and the saved file,
% not MATLAB's own table code. Exits with status 1 when a check fails.
here = fileparts(mfilename('fullpath'));
root = fileparts(fileparts(here));
warning('off', 'all');
addpath(fullfile(root, 'Functions', 'Import and Export'));
addpath(fullfile(here, 'shims'));     % after the app folder, so the shims win

work = tempname(); mkdir(work);
chosen = fullfile(work, 'chosen by the user'); mkdir(chosen);
detections = fullfile(work, 'Detections'); mkdir(detections);
audiowrite(fullfile(work, 'rec.wav'), zeros(2500, 1), 250000);
handles.data.settings.detectionfolder = detections;
handles.data.settings.audiofolder = work;
handles.data.squeakfolder = work;

% One call: 1.5 s to 1.75 s, 50 kHz to 70 kHz -> [start s, low kHz, length s, height kHz]
expected = [1.5 50 0.25 20];
mupet = struct('SyllableNumber', 1, 'SyllableStartTime_sec_', 1.5, 'minimumFrequency_kHz_', 50, ...
    'syllableDuration_msec_', 250, 'frequencyBandwidth_kHz_', 20);
raven = struct('BeginTime_s_', 1.5, 'EndTime_s_', 1.75, 'LowFreq_Hz_', 50000, 'HighFreq_Hz_', 70000);
raven.Properties.VariableNames = fieldnames(raven)';
sonic = {1.5, 1.75, 50000, 70000, 'trill'};
importers = {
    'MUPET',            @ImportFromMUPET_Callback,            mupet, 'log.csv'
    'Sonic Visualizer', @ImportFromSonicVisualizer_Callback,  sonic, 'log.csv'
    'Raven',            @import_raven_Callback,               raven, 'log.txt'};

global SHIM
failures = 0;
for k = 1:size(importers, 1)
    [name, callback, log_table, log_name] = importers{k, :};
    pick_log = {log_name, [work filesep]};
    pick_audio = {'rec.wav', [work filesep]};
    pick_save = {'imported.mat', [chosen filesep]};
    cancel = {0, 0};
    cases = {
        'imports to the chosen folder', {pick_log, pick_audio}, pick_save, true
        'cancel at the log file',       {cancel, pick_audio},   pick_save, false
        'cancel at the audio file',     {pick_log, cancel},     pick_save, false
        'cancel at the save dialog',    {pick_log, pick_audio}, cancel,    false};
    for c = 1:size(cases, 1)
        SHIM = struct('table', {log_table}, 'open', {cases{c, 2}}, 'save', {cases{c, 3}}, 'waitbars', 0, 'refreshed', 0);
        target = fullfile(chosen, 'imported.mat');
        if exist(target, 'file'), delete(target); end
        before = numel(dir(work)) + numel(dir(detections));
        problem = '';
        try
            callback([], [], handles);
            saved = exist(target, 'file') == 2;
            if saved ~= cases{c, 4}
                problem = sprintf('file in the chosen folder: %d, expected %d', saved, cases{c, 4});
            elseif saved && SHIM.refreshed ~= 1
                problem = 'the detection list was not refreshed';
            elseif saved
                data = load(target);
                if iscell(data.Calls), box = data.Calls{1, 1}; else, box = data.Calls.Box; end
                if max(abs(box - expected)) > 1e-9, problem = ['wrong box: ' mat2str(box)]; end
                if ~isfield(data, 'audiodata'), problem = 'audio information missing'; end
            end
            if isempty(problem) && numel(dir(work)) + numel(dir(detections)) ~= before
                problem = 'a stray file was written outside the chosen folder';
            end
        catch err
            problem = ['error: ' err.message];
        end
        if isempty(problem) && SHIM.waitbars ~= 0, problem = 'the progress bar stays open'; end
        if isempty(problem), verdict = 'ok  '; else, verdict = 'FAIL'; failures = failures + 1; end
        printf('%s %s: %s %s\n', verdict, name, cases{c, 1}, problem);
    end
end
confirm_recursive_rmdir(false, 'local');
rmdir(work, 's');
printf('%d failed\n', failures);
exit(failures > 0);
end
