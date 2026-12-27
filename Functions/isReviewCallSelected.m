function selected = isReviewCallSelected(data)
%ISREVIEWCALLSELECTED True only for a valid call visible in the focus view.
% A previously selected row can remain indexed while browsing empty audio.
selected = false;
if isempty(data.calls) || ~data.current_call_valid
    return
end
idx = data.currentcall;
if ~isnumeric(idx) || ~isscalar(idx) || ~isreal(idx) || ...
        ~isfinite(idx) || idx ~= fix(idx) || idx < 1 || idx > height(data.calls)
    return
end
if ~isfield(data.settings, 'focus_window_size')
    return
end
span = data.settings.focus_window_size;
center = data.focusCenter;
if ~isscalar(span) || ~isfinite(span) || span <= 0 || ...
        ~isscalar(center) || ~isfinite(center)
    return
end
box = data.calls.Box(idx, :);
left = center - span/2;
right = center + span/2;
% Positive overlap, not an endpoint-only touch.
selected = all(isfinite(box([1,3]))) && box(3) > 0 && ...
    box(1) < right && box(1) + box(3) > left;
end
