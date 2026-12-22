function [file, path] = uigetfile(varargin)
% Shim: answers with the next prepared choice; {0, 0} is Cancel.
global SHIM
choice = SHIM.open{1};
SHIM.open(1) = [];
[file, path] = choice{:};
end
