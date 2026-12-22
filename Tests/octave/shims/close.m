function close(varargin)
% Shim: closes the counted progress bar.
global SHIM
SHIM.waitbars = SHIM.waitbars - 1;
end
