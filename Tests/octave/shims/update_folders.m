function update_folders(varargin)
% Shim: counts refreshes of the file lists.
global SHIM
SHIM.refreshed = SHIM.refreshed + 1;
end
