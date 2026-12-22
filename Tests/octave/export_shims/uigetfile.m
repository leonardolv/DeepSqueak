function [names, folder] = uigetfile(varargin)
% Test stand-in: answers with the files the test chose.
global EXPORT_TEST
names = EXPORT_TEST.files; folder = [EXPORT_TEST.detections filesep];
end
