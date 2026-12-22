function writetable(rows, filename, varargin)
% Test stand-in: one line per row, so the test can read back what was written.
fid = fopen(filename, 'w'); fprintf(fid, '%s\n', rows{:}); fclose(fid);
end
