function save(file, varargin)
% Shim: Octave cannot write -v7.3 files, so the same variables go into a v7 file at the same place.
names = varargin(~strncmp(varargin, '-', 1));
data = struct();
for i = 1:numel(names), data.(names{i}) = evalin('caller', names{i}); end
builtin('save', '-mat7-binary', file, '-struct', 'data');
end
