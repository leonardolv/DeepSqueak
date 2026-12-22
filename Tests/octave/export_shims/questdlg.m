function answer = questdlg(question, varargin)
% Test stand-in: answers the two questions of export_Calls.
global EXPORT_TEST
if strncmp(question, 'Merge', 5), answer = EXPORT_TEST.merge; else, answer = 'Yes'; end
end
