classdef TestReviewSelection < matlab.unittest.TestCase
    properties
        Data
        CallbackFigure
    end
    methods(TestMethodSetup)
        function prepareCalls(testCase)
            dirFixture = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            filename = fullfile(dirFixture.Folder, 'synthetic.wav');
            fs = 250000;
            t = (0:fs-1)' / fs;
            audiowrite(filename, 0.5*sin(2*pi*50000*t), fs);
            data = squeakData(dirFixture.Folder);
            data.settings = data.defaultSettings;
            data.audiodata = audioinfo(filename);
            data.calls = table([0.1 40 0.05 20; 0.8 40 0.05 20], [1;1], ...
                categorical({'USV';'USV'}), [false;true], ...
                'VariableNames', {'Box','Score','Type','Accept'});
            data.focusCenter = 0.125;
            testCase.Data = data;
            testCase.CallbackFigure = figure('Visible', 'off');
            testCase.addTeardown(@() close(testCase.CallbackFigure));
        end
    end
    methods(Test)
        function testVisibleAndHiddenSelection(testCase)
            data = testCase.Data;
            testCase.verifyTrue(isReviewCallSelected(data));
            data.focusCenter = 0.85;
            testCase.verifyFalse(isReviewCallSelected(data));
            data.currentcall = 2;
            testCase.verifyTrue(isReviewCallSelected(data));
            data.current_call_valid = false;
            testCase.verifyFalse(isReviewCallSelected(data));
        end
        function testEmptyAndInvalidRows(testCase)
            data = testCase.Data;
            for idx = [0 3 NaN Inf 1.5]
                data.currentcall = idx;
                testCase.verifyFalse(isReviewCallSelected(data));
            end
            data.currentcall = 1;
            data.calls = data.calls([],:);
            testCase.verifyFalse(isReviewCallSelected(data));
        end
        function testHiddenCallCallbacksDoNotEditOrPlay(testCase)
            data = testCase.Data;
            data.focusCenter = 0.85;
            before = data.calls;
            handles = struct('data', data);
            guidata(testCase.CallbackFigure, handles);
            % Dispatch the actual GUIDE callbacks, not a duplicate guard.
            for callback = {'AcceptCall_Callback','RejectCall_Callback','PlayCall_Callback'}
                testCase.verifyWarning(@() DeepSqueak(callback{1}, testCase.CallbackFigure, [], handles), ...
                    'DeepSqueak:NoReviewSelection');
                testCase.verifyEqual(data.calls, before);
            end
            for key = {'a','r','1',char(127),'p'}
                event = struct('Character', key{1});
                testCase.verifyWarning(@() DeepSqueak('figure1_WindowKeyPressFcn', testCase.CallbackFigure, event, handles), ...
                    'DeepSqueak:NoReviewSelection');
                testCase.verifyEqual(data.calls, before);
            end
        end
        function testNoCallsCallbacksDoNotIndex(testCase)
            data = testCase.Data;
            data.calls = data.calls([],:);
            before = data.calls;
            handles = struct('data', data);
            guidata(testCase.CallbackFigure, handles);
            testCase.verifyWarning(@() DeepSqueak('AcceptCall_Callback', testCase.CallbackFigure, [], handles), ...
                'DeepSqueak:NoReviewSelection');
            testCase.verifyWarning(@() DeepSqueak('figure1_WindowKeyPressFcn', testCase.CallbackFigure, ...
                struct('Character', char(127)), handles), 'DeepSqueak:NoReviewSelection');
            testCase.verifyEqual(data.calls, before);
        end
        function testVisibleCallAcceptReject(testCase)
            data = testCase.Data;
            data.currentcall = 2;
            data.focusCenter = 0.825;
            % Suppress only the full redraw; actual callbacks edit the real table.
            shim = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            fid = fopen(fullfile(shim.Folder, 'update_fig.m'), 'w');
            fprintf(fid, 'function update_fig(varargin)\nend\n');
            fclose(fid);
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(shim.Folder));
            clear update_fig
            testCase.addTeardown(@() clearUpdateFig());
            handles = struct('data', data);
            guidata(testCase.CallbackFigure, handles);
            DeepSqueak('RejectCall_Callback', testCase.CallbackFigure, [], handles);
            testCase.verifyEqual(data.calls.Accept, [false;false]);
            DeepSqueak('AcceptCall_Callback', testCase.CallbackFigure, [], handles);
            testCase.verifyEqual(data.calls.Accept, [false;true]);
            testCase.verifyEqual(data.currentcall, 2);
        end
        function testHiddenReviewDetailsAreCleared(testCase)
            data = testCase.Data;
            data.focusCenter = 0.85;
            fig = figure('Visible', 'off');
            testCase.addTeardown(@() close(fig));
            ax = axes('Parent', fig);
            data.page_spect.t = 0.6:0.01:1.0;
            data.page_spect.f = [0;50000;100000];
            data.page_spect.s_display = zeros(3, numel(data.page_spect.t));
            handles = struct('data', data, 'focusWindow', ax, ...
                'current_focus_position', [0.6 0 0.5 0]);
            handles.spect = imagesc(ax, [0.6 1.0], [0 100], zeros(3, 10));
            hold(ax, 'on');
            handles.ContourScatter = scatter(ax, 1, 1);
            handles.ContourLine = line(ax, [1 2], [1 2]);
            handles.Waveform = line(ax, [1 2], [1 2]);
            for name = {'Ccalls','status','score','text19','freq','slope','duration','sinuosity','powertext','tonalitytext'}
                handles.(name{1}) = uicontrol(fig, 'Style', 'text', 'String', 'stale');
            end
            update_focus_display(handles);
            testCase.verifyEqual(get(handles.Ccalls, 'String'), 'No selected call');
            testCase.verifyEmpty(get(handles.score, 'String'));
            testCase.verifyEmpty(get(handles.Waveform, 'XData'));
            testCase.verifyEmpty(get(handles.ContourScatter, 'XData'));
        end
    end
end

function clearUpdateFig()
clear update_fig
end
