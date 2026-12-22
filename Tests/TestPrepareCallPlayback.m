classdef TestPrepareCallPlayback < matlab.unittest.TestCase
    properties
        Data
    end
    methods(TestMethodSetup)
        function prepareRecording(testCase)
            dirFixture = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            filename = fullfile(dirFixture.Folder, 'synthetic.wav');
            fs = 250000;
            t = (0:fs-1)' / fs;
            audiowrite(filename, 0.5*sin(2*pi*50000*t), fs);
            data = squeakData(dirFixture.Folder);
            data.settings = data.defaultSettings;
            data.audiodata = audioinfo(filename);
            data.calls = table([0.1 40 0.0001 20], 'VariableNames', {'Box'});
            testCase.Data = data;
        end
    end
    methods(Test)
        function testVeryShortRealUltrasonicCall(testCase)
            testCase.Data.settings.playback_rate = 1;
            audio = prepareCallPlayback(testCase.Data);
            testCase.verifyGreaterThan(numel(audio), 0);
            testCase.verifyLessThan(numel(audio), 1000);
            testCase.verifyTrue(all(isfinite(audio)));
            testCase.verifyGreaterThan(max(abs(audio)), 0);
        end
        function testNormalCallKeepsOriginalFade(testCase)
            data = testCase.Data;
            data.calls.Box(3) = 0.02;
            raw = data.AudioSamples(0.1, 0.12);
            expected = resample(raw(:), 192000, 12500);
            expected = expected - mean(expected);
            w = hamming(2000);
            expected(1:1000) = expected(1:1000) .* w(1:1000);
            expected(end-999:end) = expected(end-999:end) .* w(1001:2000);
            testCase.verifyEqual(prepareCallPlayback(data), expected, 'AbsTol', 1e-12);
        end
        function testStaleSelection(testCase)
            testCase.Data.current_call_valid = false;
            testCase.verifyError(@() prepareCallPlayback(testCase.Data), 'DeepSqueak:NoSelectedCall');
        end
        function testNoCalls(testCase)
            testCase.Data.calls = testCase.Data.calls([],:);
            testCase.verifyError(@() prepareCallPlayback(testCase.Data), 'DeepSqueak:NoSelectedCall');
        end
        function testInvalidRate(testCase)
            for value = [0 -1 NaN Inf]
                testCase.Data.settings.playback_rate = value;
                testCase.verifyError(@() prepareCallPlayback(testCase.Data), 'DeepSqueak:InvalidPlaybackRate');
            end
        end
        function testFractionalPlaybackRate(testCase)
            testCase.Data.settings.playback_rate = 0.333333;
            audio = prepareCallPlayback(testCase.Data);
            testCase.verifyGreaterThan(numel(audio), 0);
            testCase.verifyTrue(all(isfinite(audio)));
        end
    end
end
