function t = table(varargin)
% Shim: a struct with one field per variable.
names = varargin{end};
t = struct();
for i = 1:numel(names), t.(names{i}) = varargin{i}; end
end
