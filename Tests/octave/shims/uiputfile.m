function [file, path] = uiputfile(varargin)
% Shim: answers with the prepared choice; {0, 0} is Cancel.
global SHIM
[file, path] = SHIM.save{:};
end
