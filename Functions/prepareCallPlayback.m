function audio = prepareCallPlayback(data)
%PREPARECALLPLAYBACK Prepare the selected call for the 192 kHz audio player.
% This function does not modify the detection table or play audio itself.
if isempty(data.calls) || ~data.current_call_valid || ...
        data.currentcall < 1 || data.currentcall > height(data.calls) || isempty(data.audiodata)
    error('DeepSqueak:NoSelectedCall', 'Load a detection file and select a call before playing audio.');
end
rate = data.settings.playback_rate;
if ~isnumeric(rate) || ~isscalar(rate) || ~isreal(rate) || ~isfinite(rate) || rate <= 0
    error('DeepSqueak:InvalidPlaybackRate', 'Set a finite, positive playback rate, for example 0.05.');
end
% resample requires integer numerator and denominator values.
playbackRate = round(data.audiodata.SampleRate * rate);
if ~isfinite(playbackRate) || playbackRate < 1
    error('DeepSqueak:InvalidPlaybackRate', 'Playback rate is outside the usable audio sample-rate range.');
end
box = data.calls.Box(data.currentcall,:);
audio = data.AudioSamples(box(1), box(1) + box(3));
if isempty(audio)
    error('DeepSqueak:NoCallAudio', 'The selected call contains no audio samples.');
end
audio = resample(audio(:), 192000, playbackRate);
audio = audio - mean(audio);
% Fade both ends without indexing beyond a short call or overlapping fades.
fadeCount = min(1000, floor(numel(audio)/2));
if fadeCount > 0
    w = hamming(2 * fadeCount);
    audio(1:fadeCount) = audio(1:fadeCount) .* w(1:fadeCount);
    audio(end-fadeCount+1:end) = audio(end-fadeCount+1:end) .* w(fadeCount+1:end);
end
end
