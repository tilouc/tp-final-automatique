function S = infos_reponse(t, y, yfin)
t = t(:); y = y(:);
t10 = t(find(y >= 0.1*yfin, 1));
t90 = t(find(y >= 0.9*yfin, 1));
S.RiseTime = t90 - t10;
dehors = find(abs(y - yfin) > 0.05*abs(yfin), 1, 'last');
S.SettlingTime = t(min(dehors + 1, numel(t)));
S.Overshoot = max(0, (max(y) - yfin) / yfin * 100);
S.Peak = max(y);
S.SteadyState = yfin;
end
