function run_export_tests()
% Runs the real export_Calls in GNU Octave with stand-ins for dialogs and tables:
%   octave --no-gui --path Tests/octave --eval run_export_tests
here = fileparts(mfilename('fullpath'));
root = fileparts(fileparts(here));
addpath(fullfile(root, 'Functions', 'Import and Export'));
addpath(fullfile(here, 'export_shims'));   % last, so it wins over the originals

failed = 0;
failed += check('merging keeps the separate exports of an earlier run', @merge_keeps_earlier_exports);
failed += check('merging writes one header and every row', @merge_writes_all_rows);
failed += check('separate export replaces its own earlier file', @separate_replaces_its_own_file);
if failed > 0, error('%d of 3 export tests failed', failed); end
printf('3 of 3 export tests passed\n');
end

function bad = check(name, fn)
global EXPORT_TEST
folder = tempname(); mkdir(folder);
EXPORT_TEST = struct('files', {{'mouse1.mat', 'mouse2.mat'}}, 'detections', folder, 'output', folder, 'merge', 'No');
unwind_protect
  try
    fn(folder); bad = 0; printf('ok      %s\n', name);
  catch err
    bad = 1; printf('FAILED  %s: %s\n', name, err.message);
  end
unwind_protect_cleanup
  confirm_recursive_rmdir(false, 'local'); rmdir(folder, 's');
end
end

function export_all()
handles = struct('data', struct('settings', struct('detectionfolder', '')));
export_Calls(@rows_of, '_Stats.csv', [], [], handles);
end

function rows = rows_of(~, ~, ~, ~, ~, file, ~)
[~, name] = fileparts(file);
rows = {'header'; [name ' call 1']; [name ' call 2']};
end

function put(folder, name, text)
fid = fopen(fullfile(folder, name), 'w'); fputs(fid, text); fclose(fid);
end

function merge_keeps_earlier_exports(folder)
global EXPORT_TEST
put(folder, 'mouse1_Stats.csv', 'earlier 1'); put(folder, 'mouse2_Stats.csv', 'earlier 2');
EXPORT_TEST.merge = 'Yes';
export_all();
for k = 1:2
  file = fullfile(folder, sprintf('mouse%d_Stats.csv', k));
  assert(exist(file, 'file') == 2, 'mouse%d_Stats.csv was deleted', k);
  assert(strcmp(fileread(file), sprintf('earlier %d', k)));
end
end

function merge_writes_all_rows(folder)
global EXPORT_TEST
EXPORT_TEST.merge = 'Yes';
export_all();
made = dir(fullfile(folder, '*_merged_Stats.csv'));
assert(numel(made) == 1);
expected = sprintf('%s\n', 'header', 'mouse1 call 1', 'mouse1 call 2', 'mouse2 call 1', 'mouse2 call 2');
assert(strcmp(fileread(fullfile(folder, made.name)), expected));
end

function separate_replaces_its_own_file(folder)
put(folder, 'mouse1_Stats.csv', repmat('old line', 1, 50)); put(folder, 'other_Stats.csv', 'mine');
export_all();
for k = 1:2
  text = fileread(fullfile(folder, sprintf('mouse%d_Stats.csv', k)));
  assert(strcmp(text, sprintf('header\nmouse%d call 1\nmouse%d call 2\n', k, k)));
end
assert(strcmp(fileread(fullfile(folder, 'other_Stats.csv')), 'mine'));
end
