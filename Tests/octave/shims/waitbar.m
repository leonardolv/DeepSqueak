function h = waitbar(varargin)
% Shim: counts open progress bars (a call with a text creates one).
global SHIM
h = 1;
if nargin > 1 && ischar(varargin{2}), SHIM.waitbars = SHIM.waitbars + 1; end
end
